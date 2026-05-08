#!/usr/bin/env node
/**
 * RPOW2 Auto-Miner Bot (Docker 版本)
 * 基于 Hashcash (SHA-256) 的工作量证明挖矿
 *
 * 功能:
 * - 自动登录 (Magic Link)
 * - 自动挖矿 (计算满足难度的 nonce)
 * - 自动重试 (exponential backoff)
 * - 会话过期自动重新登录
 */

import { createHash } from 'node:crypto';

// ─── 配置 ────────────────────────────────────────────────────────────────
const CONFIG = {
  SERVER_URL: process.env.RPOW_SERVER_URL || 'http://localhost:8080',
  EMAIL: process.env.RPOW_EMAIL || '',
  SESSION_COOKIE: process.env.RPOW_SESSION_COOKIE || '',
  RETRY_DELAY_MS: parseInt(process.env.RETRY_DELAY_MS || '5000'),
  MAX_RETRIES: parseInt(process.env.MAX_RETRIES || '999999'),
  MINE_INTERVAL_MS: parseInt(process.env.MINE_INTERVAL_MS || '0'),
  LOG_LEVEL: process.env.LOG_LEVEL || 'info',
};

// ─── 日志系统 ──────────────────────────────────────────────────────────────
function log(level, msg, data) {
  const ts = new Date().toISOString();
  const line = data ? `${msg} ${JSON.stringify(data)}` : msg;
  console.log(`[${ts}] [${level.toUpperCase()}] ${line}`);
}

const info = (msg, d) => log('info', msg, d);
const warn = (msg, d) => log('warn', msg, d);
const error = (msg, d) => log('error', msg, d);
const debug = (msg, d) => {
  if (CONFIG.LOG_LEVEL === 'debug' || CONFIG.LOG_LEVEL === 'trace') {
    log('debug', msg, d);
  }
};

function sleep(ms) {
  return new Promise(resolve => setTimeout(resolve, ms));
}

// ─── Hashcash 挖矿算法 ────────────────────────────────────────────────────
/**
 * 计算哈希值的尾部连续零位数
 */
function trailingZeroBits(hash) {
  let count = 0;
  for (let i = hash.length - 1; i >= 0; i--) {
    const byte = hash[i];
    if (byte === 0) { count += 8; continue; }
    for (let bit = 0; bit < 8; bit++) {
      if ((byte >> bit) & 1) return count;
      count++;
    }
    break;
  }
  return count;
}

/**
 * 核心挖矿函数 - 寻找满足难度要求的 nonce
 * @param {Buffer} noncePrefix - 挑战的 nonce 前缀
 * @param {number} difficultyBits - 难度位数（需要多少个尾部零）
 * @returns {bigint} 满足条件的 nonce
 */
function mine(noncePrefix, difficultyBits) {
  info(`⛏️  开始挖矿... 难度=${difficultyBits} bits`);

  const buf = Buffer.alloc(noncePrefix.length + 8);
  noncePrefix.copy(buf, 0);

  const startTime = Date.now();
  let nonce = 0n;
  let lastLog = startTime;

  while (true) {
    // 将 nonce 写入 buffer（小端序）
    let x = nonce;
    for (let i = 0; i < 8; i++) {
      buf[noncePrefix.length + i] = Number(x & 0xffn);
      x >>= 8n;
    }

    // 计算 SHA-256 哈希
    const hash = createHash('sha256').update(buf).digest();

    // 检查是否满足难度要求
    if (trailingZeroBits(hash) >= difficultyBits) {
      const elapsed = ((Date.now() - startTime) / 1000).toFixed(1);
      info(`✅ 找到解! nonce=${nonce} 耗时=${elapsed}s`);
      return nonce;
    }

    nonce++;

    // 每 65536 次 nonce 记录一次进度
    if ((nonce & 0xffffn) === 0n) {
      const now = Date.now();
      if (now - lastLog > 4000) {
        const hashes = Number(nonce);
        const elapsedSec = (now - startTime) / 1000;
        const mh = hashes / elapsedSec / 1_000_000;
        debug(`  进度: ${nonce} 哈希, ${mh.toFixed(2)} MH/s`);
        lastLog = now;
      }
    }
  }
}

// ─── API 客户端 ────────────────────────────────────────────────────────────
async function apiGet(path, cookie) {
  return fetch(`${CONFIG.SERVER_URL}${path}`, { headers: { Cookie: cookie } });
}

async function apiPost(path, cookie, body) {
  return fetch(`${CONFIG.SERVER_URL}${path}`, {
    method: 'POST',
    headers: { 'Content-Type': 'application/json', Cookie: cookie },
    body: body ? JSON.stringify(body) : undefined,
  });
}

async function apiPostEmpty(path, cookie) {
  return fetch(`${CONFIG.SERVER_URL}${path}`, {
    method: 'POST',
    headers: { Cookie: cookie },
  });
}

/**
 * 获取挖矿挑战
 */
async function getChallenge(cookie) {
  const res = await apiPostEmpty('/challenge', cookie);
  if (!res.ok) {
    const body = await res.json().catch(() => ({}));
    throw new Error(`获取挑战失败: ${res.status} ${JSON.stringify(body)}`);
  }
  return res.json();
}

/**
 * 提交挖矿解决方案并铸造代币
 */
async function submitMint(cookie, challengeId, solutionNonce) {
  const res = await apiPost('/mint', cookie, {
    challenge_id: challengeId,
    solution_nonce: solutionNonce.toString(),
  });
  const body = await res.json().catch(() => ({}));
  if (!res.ok) throw new Error(`铸造失败: ${res.status} ${JSON.stringify(body)}`);
  return body;
}

// ─── 认证系统 ───────────────────────────────────────────────────────────────
/**
 * 从测试收件箱获取 Magic Link（仅用于 RPOW_TEST_INBOX=true 模式）
 */
async function getTestMagicLink(email) {
  try {
    const res = await fetch(`${CONFIG.SERVER_URL}/test/last-link/${encodeURIComponent(email)}?json=1`);
    if (!res.ok) return null;
    const data = await res.json();
    return data?.link || null;
  } catch { return null; }
}

/**
 * 请求 Magic Link
 */
async function requestMagicLink(email) {
  const res = await apiPost('/auth/request', '', { email });
  if (res.status === 429) {
    const body = await res.json();
    const waitMs = (body.retry_after || 30) * 1000;
    warn(`请求频率限制。等待 ${body.retry_after}s...`);
    await sleep(waitMs);
    return false;
  }
  return res.ok;
}

/**
 * 验证 Magic Link 并获取 Session Cookie
 */
async function verifyMagicLink(token) {
  const res = await fetch(`${CONFIG.SERVER_URL}/auth/verify?token=${token}`, {
    redirect: 'manual',
  });
  const setCookie = res.headers.get('set-cookie');
  if (!setCookie) return null;
  const match = setCookie.match(/rpow_session=([^;]+)/);
  return match ? `rpow_session=${match[1]}` : null;
}

/**
 * 自动登录流程
 */
async function autoLogin(email) {
  info(`🔐 自动登录: ${email}...`);

  // 1. 请求 Magic Link
  const ok = await requestMagicLink(email);
  if (!ok) throw new Error('请求 Magic Link 失败');

  await sleep(1000);

  // 2. 从测试收件箱获取 Magic Link
  const link = await getTestMagicLink(email);
  if (!link) {
    throw new Error('测试收件箱不可用。请确保服务器 RPOW_TEST_INBOX=true');
  }

  // 3. 提取 token
  const url = new URL(link);
  const token = url.searchParams.get('token');
  if (!token) throw new Error('Magic Link 中未找到 token');

  // 4. 验证并获取 Session Cookie
  const cookie = await verifyMagicLink(token);
  if (!cookie) throw new Error('验证 Magic Link 失败');

  info(`✅ 登录成功! Cookie: ${cookie.substring(0, 30)}...`);
  return cookie;
}

// ─── 挖矿循环 ───────────────────────────────────────────────────────────────
async function mineLoop(cookie) {
  let totalMined = 0;
  let consecutiveErrors = 0;
  const MAX_CONSECUTIVE_ERRORS = 10;

  info(`🚀 开始挖矿循环...`);

  while (true) {
    try {
      // 1. 获取挑战
      info(`📋 请求挑战...`);
      const challenge = await getChallenge(cookie);
      info(`📋 收到挑战`, {
        id: challenge.challenge_id.substring(0, 8) + '...',
        bits: challenge.difficulty_bits,
      });

      // 2. 挖矿
      const prefix = Buffer.from(challenge.nonce_prefix, 'hex');
      const solution = mine(prefix, challenge.difficulty_bits);

      // 3. 提交解决方案
      info(`📤 提交解决方案...`);
      const result = await submitMint(cookie, challenge.challenge_id, solution);

      totalMined++;
      consecutiveErrors = 0;

      info(`🎉 代币 #${totalMined} 铸造成功!`, {
        token_id: result.token?.id?.substring(0, 8) + '...',
        value: result.token?.value,
      });

      // 等待间隔（如果配置）
      if (CONFIG.MINE_INTERVAL_MS > 0) {
        await sleep(CONFIG.MINE_INTERVAL_MS);
      }
    } catch (err) {
      consecutiveErrors++;
      const msg = err?.message || String(err);

      // 检查是否应该退出
      if (msg.includes('SUPPLY_EXHAUSTED') || msg.includes('21M cap')) {
        info(`🏁 代币供应耗尽! 总共挖到: ${totalMined}`);
        break;
      }

      // 检查会话是否过期
      if (msg.includes('UNAUTHORIZED') || msg.includes('login required')) {
        error(`🔒 会话已过期!`);
        throw new Error('SESSION_EXPIRED');
      }

      error(`❌ 错误 #${consecutiveErrors}: ${msg}`);

      // 错误过多时重启会话
      if (consecutiveErrors >= MAX_CONSECUTIVE_ERRORS) {
        error(`💀 错误过多。重启会话...`);
        throw new Error('TOO_MANY_ERRORS');
      }

      // 指数退避重试
      const delay = Math.min(CONFIG.RETRY_DELAY_MS * consecutiveErrors, 60000);
      warn(`🔄 ${delay / 1000}s 后重试...`);
      await sleep(delay);
    }
  }

  return totalMined;
}

// ─── 主程序 ─────────────────────────────────────────────────────────────────
async function main() {
  info('═══════════════════════════════════════');
  info('  RPOW2 自动挖矿机器人 (Docker)');
  info(`  服务器: ${CONFIG.SERVER_URL}`);
  info(`  邮箱:   ${CONFIG.EMAIL || '(使用 SESSION_COOKIE)'}`);
  info('═══════════════════════════════════════');

  let cookie = CONFIG.SESSION_COOKIE;
  let retries = 0;

  while (retries < CONFIG.MAX_RETRIES) {
    try {
      // 如果没有 cookie，则自动登录
      if (!cookie) {
        if (!CONFIG.EMAIL) {
          error('请在环境变量中设置 RPOW_EMAIL 或 RPOW_SESSION_COOKIE');
          process.exit(1);
        }
        cookie = await autoLogin(CONFIG.EMAIL);
      }

      // 执行挖矿循环
      await mineLoop(cookie);
      break;

    } catch (err) {
      const msg = err?.message || String(err);
      retries++;

      // 处理会话过期
      if (msg === 'SESSION_EXPIRED' || msg === 'TOO_MANY_ERRORS') {
        warn(`🔄 会话重置。尝试 ${retries}/${CONFIG.MAX_RETRIES}`);
        cookie = '';
        await sleep(CONFIG.RETRY_DELAY_MS);
      } else {
        error(`致命错误: ${msg}`);
        const delay = Math.min(CONFIG.RETRY_DELAY_MS * retries, 120000);
        warn(`🔄 ${delay / 1000}s 后重启... (${retries}/${CONFIG.MAX_RETRIES})`);
        await sleep(delay);
      }
    }
  }

  info('🏁 挖矿结束。');
}

main().catch(err => {
  error('未捕获的异常', err);
  process.exit(1);
});
