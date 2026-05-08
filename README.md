# RPOW2 Docker 挖矿程序

基于 Hashcash (SHA-256) 工作量证明的自动挖矿机器人。

## 📋 目录

- [项目简介](#项目简介)
- [技术原理](#技术原理)
- [快速开始](#快速开始)
- [配置说明](#配置说明)
- [使用方法](#使用方法)
- [监控与日志](#监控与日志)
- [常见问题](#常见问题)

---

## 项目简介

RPOW2 (Reusable Proofs of Work) 是对 Hal Finney 原始 RPOW 项目的现代致敬。本程序是一个全自动的挖矿机器人，可以：

- ✅ 自动登录（通过 Magic Link）
- ✅ 自动挖矿（计算满足 SHA-256 难度要求的 nonce）
- ✅ 自动重试（指数退避策略）
- ✅ 会话过期自动重新登录
- ✅ 供应耗尽自动退出
- ✅ Docker 容器化部署

**代币总供应量**: 21,000,000（类似比特币）

---

## 技术原理

### Hashcash 工作量证明

挖矿算法基于 **Hashcash**，使用 **SHA-256** 哈希函数：

```
1. 服务器生成一个 nonce_prefix（随机前缀）
2. 矿工需要找到一个 nonce，使得:
   SHA256(nonce_prefix + nonce) 的尾部有足够的零位数

3. 零位数越多，难度越高
   - 难度 20 bits: 平均约 1,048,576 次哈希
   - 难度 22 bits: 平均约 4,194,304 次哈希
4. 找到解后提交，服务器验证并铸造代币
```

### 难度参数

| 难度位数 | 平均尝试次数 | 预计耗时 (Node.js) |
|---------|------------|------------------|
| 18      | ~262,144   | ~1-2 秒          |
| 20      | ~1,048,576 | ~5-10 秒         |
| 22      | ~4,194,304 | ~20-40 秒        |

---

## 快速开始

### 前置要求

- Docker (>= 20.10)
- Docker Compose (>= 2.0)
- RPOW2 服务器地址

### 方法一：使用 Docker Compose（推荐）

1. **克隆或下载文件**

```bash
# 进入项目目录
cd /path/to/rpow2-miner
```

2. **配置环境变量**

编辑 `docker-compose.yml`，修改以下配置：

```yaml
environment:
  - RPOW_SERVER_URL=https://your-rpow2-server.com  # 修改为你的服务器地址
  - RPOW_EMAIL=your-email@example.com              # 修改为你的邮箱
```

3. **启动挖矿**

```bash
docker-compose up -d
```

4. **查看日志**

```bash
docker-compose logs -f
```

### 方法二：使用 Docker CLI

```bash
# 构建镜像
docker build -t rpow2-miner .

# 运行容器
docker run -d \
  --name rpow2-miner \
  --restart unless-stopped \
  -e RPOW_SERVER_URL=https://your-rpow2-server.com \
  -e RPOW_EMAIL=your-email@example.com \
  -e LOG_LEVEL=info \
  rpow2-miner

# 查看日志
docker logs -f rpow2-miner
```

### 方法三：本地运行（开发）

```bash
# 安装 Node.js 22+
node --version  # 应该 >= 22

# 设置环境变量
export RPOW_SERVER_URL=https://your-rpow2-server.com
export RPOW_EMAIL=your-email@example.com

# 运行
node --experimental-strip-types miner.ts
```

---

## 配置说明

### 环境变量

| 变量名 | 必需 | 默认值 | 说明 |
|-------|------|--------|------|
| `RPOW_SERVER_URL` | ✅ | `http://localhost:8080` | RPOW2 服务器地址 |
| `RPOW_EMAIL` | ⚠️ | `""` | 登录邮箱（与 SESSION_COOKIE 二选一） |
| `RPOW_SESSION_COOKIE` | ⚠️ | `""` | 会话 Cookie（与 EMAIL 二选一，优先级更高） |
| `RETRY_DELAY_MS` | ❌ | `5000` | 重试延迟（毫秒） |
| `MAX_RETRIES` | ❌ | `999999` | 最大重试次数 |
| `MINE_INTERVAL_MS` | ❌ | `0` | 挖矿间隔（0=连续挖矿） |
| `LOG_LEVEL` | ❌ | `info` | 日志级别: `debug`, `info`, `warn`, `error` |

### 认证方式

#### 方式一：邮箱 + Magic Link（推荐用于测试环境）

当服务器设置了 `RPOW_TEST_INBOX=true` 时，可以自动登录：

```yaml
environment:
  - RPOW_EMAIL=your-email@example.com
```

流程：
1. 服务器发送 Magic Link（但不真正发邮件，存储在测试收件箱）
2. 矿工自动从测试收件箱获取链接
3. 自动验证并获取 Session Cookie

#### 方式二：手动获取 Session Cookie（推荐用于生产环境）

1. 在浏览器登录 RPOW2 网站
2. 打开浏览器开发者工具 (F12)
3. 切换到 **Application** 或 **Storage** 标签
4. 找到 Cookies → 选择你的域名
5. 复制 `rpow_session` 的值
6. 配置环境变量：

```yaml
environment:
  - RPOW_SESSION_COOKIE=rpow_session=your_session_value_here
```

---

## 使用方法

### 基本操作

```bash
# 启动挖矿
docker-compose up -d

# 查看实时日志
docker-compose logs -f

# 停止挖矿
docker-compose down

# 重启挖矿
docker-compose restart

# 查看容器状态
docker-compose ps
```

### 多实例挖矿

如果想要并行挖矿（需要多个邮箱），修改 `docker-compose.yml`：

```yaml
services:
  miner-1:
    build: .
    container_name: rpow2-miner-1
    environment:
      - RPOW_SERVER_URL=https://your-server.com
      - RPOW_EMAIL=email1@example.com

  miner-2:
    build: .
    container_name: rpow2-miner-2
    environment:
      - RPOW_SERVER_URL=https://your-server.com
      - RPOW_EMAIL=email2@example.com
```

---

## 监控与日志

### 日志级别

| 级别 | 说明 |
|------|------|
| `error` | 只显示错误 |
| `warn` | 显示警告和错误 |
| `info` | 显示一般信息（推荐） |
| `debug` | 显示调试信息（包含哈希速度） |

### 日志示例

```
[2026-05-08T12:34:56.789Z] [INFO] ════════════════════════════════════════
[2026-05-08T12:34:56.789Z] [INFO]   RPOW2 自动挖矿机器人 (Docker)
[2026-05-08T12:34:56.789Z] [INFO]   服务器: https://rpow2.com
[2026-05-08T12:34:56.789Z] [INFO]   邮箱:   user@example.com
[2026-05-08T12:34:56.789Z] [INFO] ════════════════════════════════════════
[2026-05-08T12:34:57.123Z] [INFO] 🔐 自动登录: user@example.com...
[2026-05-08T12:34:58.456Z] [INFO] ✅ 登录成功! Cookie: rpow_session=abc123...
[2026-05-08T12:34:59.789Z] [INFO] 🚀 开始挖矿循环...
[2026-05-08T12:35:00.012Z] [INFO] 📋 请求挑战...
[2026-05-08T12:35:00.345Z] [INFO] 📋 收到挑战 {"id":"a1b2c3d4...","bits":20}
[2026-05-08T12:35:00.345Z] [INFO] ⛏️  开始挖矿... 难度=20 bits
[2026-05-08T12:35:05.678Z] [INFO] ✅ 找到解! nonce=123456 耗时=5.3s
[2026-05-08T12:35:05.901Z] [INFO] 📤 提交解决方案...
[2026-05-08T12:35:06.234Z] [INFO] 🎉 代币 #1 铸造成功! {"token_id":"e5f6g7h8...","value":1}
```

### 性能指标

在 debug 日志级别下，会显示实时哈希速度：

```
[2026-05-08T12:35:02.345Z] [DEBUG]   进度: 65536 哈希, 12.45 MH/s
```

---

## 常见问题

### 1. 登录失败: "测试收件箱不可用"

**原因**: 服务器未启用 `RPOW_TEST_INBOX=true`

**解决方案**:
- 如果是测试环境，确保服务器配置了 `RPOW_TEST_INBOX=true`
- 如果是生产环境，使用 `RPOW_SESSION_COOKIE` 方式认证

### 2. "获取挑战失败: 401 Unauthorized"

**原因**: 会话已过期

**解决方案**:
- 程序会自动重新登录，无需手动干预
- 如果持续失败，检查 `RPOW_EMAIL` 或 `RPOW_SESSION_COOKIE` 是否正确

### 3. "请求频率限制"

**原因**: 请求过于频繁触发了速率限制

**解决方案**:
- 程序会自动等待并重试
- 可以增加 `RETRY_DELAY_MS` 值来降低请求频率

### 4. "代币供应耗尽"

**原因**: 已达到 21,000,000 代币上限

**解决方案**:
- 这是正常情况，挖矿已全部完成
- 程序会自动退出

### 5. 挖矿速度太慢

**可能原因**:
- 难度太高（服务器端配置）
- 容器资源限制过低

**解决方案**:
- 检查服务器 `DIFFICULTY_BITS` 配置
- 增加 Docker 容器的 CPU 限制：
  ```yaml
  deploy:
    resources:
      limits:
        cpus: '2'  # 增加到 2 核
  ```

### 6. 如何查看已挖到的代币？

访问 RPOW2 网站的钱包页面查看余额。

---

## 技术栈

| 组件 | 技术 |
|------|------|
| 运行时 | Node.js 22 |
| 语言 | TypeScript |
| 哈希算法 | SHA-256 (Hashcash) |
| 容器化 | Docker + Docker Compose |
| 基础镜像 | node:22-alpine |

---

## 安全提示

- ⚠️ **不要在生产环境中使用 `RPOW_TEST_INBOX=true`**
- ⚠️ **妥善保管 Session Cookie**，泄露可能导致资产损失
- ⚠️ **建议使用独立的 RPOW2 服务器**，避免使用公共服务器

---

## 许可证

MIT License

---

## 参考资源

- [RPOW2 官网](https://rpow2.com)
- [原始 RPOW 项目 (Hal Finney)](https://github.com/deosai/rpow)
- [RPOW Railway 部署](https://github.com/aldiboncel49-lgtm/rpow-railway)
- [RPOW 原始项目](https://github.com/frkrueger/rpow)

---

**祝你挖矿愉快！🎉**
