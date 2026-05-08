# RPOW2 Session Cookie 获取指南

由于官方服务器 `https://rpow2.com` 不支持测试模式的邮箱登录，你需要使用 **Session Cookie** 方式进行认证。

---

## 📋 获取 Session Cookie 步骤

### 方法一：使用浏览器开发者工具（推荐）

#### 1. 访问 RPOW2 官网

在你的浏览器中打开：
```
https://rpow2.com/#/login
```

#### 2. 登录账号

1. 输入你的邮箱地址
2. 点击 "Send Link" 按钮
3. **检查你的邮箱**，找到来自 RPOW2 的 Magic Link 邮件
4. 点击邮件中的链接完成登录

#### 3. 打开开发者工具

- **Chrome/Edge**: 按 `F12` 或右键点击页面 → "检查" → 切换到 "Application" 标签
- **Firefox**: 按 `F12` 或右键点击页面 → "检查元素" → 切换到 "存储" 标签
- **Safari**: 需要先在 Safari 偏好设置中启用"开发"菜单，然后按 `Cmd+Opt+I`

#### 4. 找到 Cookie

**Chrome/Edge:**
```
左侧菜单 → Application → Cookies → https://rpow2.com
```

**Firefox:**
```
左侧菜单 → 存储 → Cookie → https://rpow2.com
```

#### 5. 复制 Cookie 值

找到名为 `rpow_session` 的 Cookie，复制它的值（通常是一个长字符串）。

例如：
```
名称: rpow_session
值: eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9.eyJ1c2VyX2lkIjoiYWJjMTIz...
```

你只需要复制值部分（`eyJhbGci...`），不需要 `rpow_session=` 前缀。

---

## 📝 配置挖矿程序

### 1. 更新 .env 文件

编辑 `/workspace/.env` 文件：

```bash
nano /workspace/.env
```

修改为以下内容：

```env
# RPOW2 服务器地址
RPOW_SERVER_URL=https://rpow2.com

# 邮箱登录（暂时禁用）
# RPOW_EMAIL=miner@rpow2.local

# Session Cookie（使用你刚才复制的值）
RPOW_SESSION_COOKIE=rpow_session=eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9.eyJ1c2VyX2lkIjoiYWJjMTIz...

# 挖矿配置
RETRY_DELAY_MS=5000
MAX_RETRIES=999999
MINE_INTERVAL_MS=0
LOG_LEVEL=info
```

**重要**：确保 Cookie 值前面有 `rpow_session=` 前缀，完整格式如上所示。

### 2. 保存并退出

- 如果使用 `nano`：按 `Ctrl+X` → 按 `Y` → 按 `Enter` 保存

### 3. 重新启动容器

```bash
cd /workspace
docker-compose up -d
```

### 4. 查看日志

```bash
docker-compose logs -f
```

如果配置正确，你应该看到：

```
[INFO] ═══════════════════════════════════════
[INFO]   RPOW2 自动挖矿机器人 (Docker)
[INFO]   服务器: https://rpow2.com
[INFO]   邮箱:   (使用 SESSION_COOKIE)
[INFO] ═══════════════════════════════════════
[INFO] 🚀 开始挖矿循环...
[INFO] 📋 请求挑战...
```

---

## 🔍 常见问题

### Q1: Cookie 过期了怎么办？

**症状**: 日志显示 "UNAUTHORIZED" 或 "会话已过期"

**解决**:
1. 重新登录 RPOW2 网站
2. 获取新的 Cookie 值
3. 更新 `.env` 文件
4. 重启容器：`docker-compose restart`

### Q2: 如何验证 Cookie 是否有效？

在浏览器中访问 `https://rpow2.com/#/mine`，如果能正常显示钱包页面，说明 Cookie 仍然有效。

### Q3: 为什么不能用邮箱登录？

官方的 `https://rpow2.com` 服务器会发送**真实的邮件**到你的邮箱，而不是测试模式。测试模式的邮箱登录仅在你自己部署的 RPOW2 服务器上启用 `RPOW_TEST_INBOX=true` 时才可用。

### Q4: Cookie 安全吗？

Session Cookie 是临时的，通常 24-48 小时后过期。不要将其分享给他人或提交到公共代码仓库。

---

## 📞 获取帮助

如果遇到问题：

1. 查看详细日志：
   ```bash
   docker-compose logs --tail=100
   ```

2. 检查容器状态：
   ```bash
   docker-compose ps
   ```

3. 重新构建镜像：
   ```bash
   docker-compose down
   docker-compose build --no-cache
   docker-compose up -d
   ```

---

**准备好 Session Cookie 后，告诉我，我会帮你完成最后的配置！**
