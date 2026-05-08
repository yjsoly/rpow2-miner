# RPOW2 挖矿程序 - 快速部署指南

欢迎使用 RPOW2 Docker 挖矿程序！本程序可以 24/7 自动挖掘 RPOW2 代币。

---

## 📦 包含内容

- ✅ Docker 容器化部署
- ✅ 自动错误恢复
- ✅ 一键启动脚本
- ✅ 详细配置文档
- ✅ 完整使用指南

---

## 🚀 快速开始（5 分钟）

### 前置要求

- Docker (>= 20.10)
- Docker Compose (>= 2.0)
- RPOW2 账号（邮箱）

### 安装步骤

#### 1. 解压文件

```bash
tar -xzf rpow2-miner-v1.0.0.tar.gz
cd rpow2-miner
```

#### 2. 配置环境变量

复制配置模板：

```bash
cp .env.example .env
```

编辑 `.env` 文件：

```bash
nano .env  # 或使用其他编辑器
```

修改以下必需配置：

```env
# RPOW2 服务器地址（必须使用 API 服务器）
RPOW_SERVER_URL=https://api.rpow2.com

# 认证方式（二选一）

# 方式一：使用 Session Cookie（推荐）
RPOW_SESSION_COOKIE=rpow_session=你的Cookie值

# 方式二：使用邮箱（需要服务器支持 TEST_INBOX）
# RPOW_EMAIL=your-email@example.com
```

**重要**：如何获取 Session Cookie？

1. 访问 https://rpow2.com/#/login
2. 输入邮箱并登录
3. 按 `F12` 打开开发者工具
4. 切换到 "Application" 标签
5. Cookies → https://rpow2.com
6. 复制 `rpow_session` 的值
7. 格式：`rpow_session=复制的值`

#### 3. 启动挖矿

**方式一：使用 Make（推荐）**

```bash
make build
make start
```

**方式二：使用 Docker Compose**

```bash
docker-compose build
docker-compose up -d
```

**方式三：使用启动脚本**

```bash
chmod +x start.sh
./start.sh
```

#### 4. 查看日志

```bash
docker-compose logs -f
```

如果看到以下输出，说明挖矿成功：

```
[INFO] ═══════════════════════════════════════
[INFO]   RPOW2 自动挖矿机器人 (Docker)
[INFO] ═══════════════════════════════════════
[INFO] 🚀 开始挖矿循环...
[INFO] 📋 收到挑战 {"id":"...","bits":26}
[INFO] ⛏️  开始挖矿... 难度=26 bits
[INFO] ✅ 找到解! nonce=xxx 耗时=xx.xs
[INFO] 🎉 代币 #1 铸造成功!
```

---

## 📋 配置选项

在 `.env` 文件中可以配置以下选项：

| 参数 | 默认值 | 说明 |
|------|--------|------|
| `RPOW_SERVER_URL` | https://api.rpow2.com | RPOW2 API 服务器地址 |
| `RPOW_SESSION_COOKIE` | (必填) | Session Cookie 值 |
| `RPOW_EMAIL` | (可选) | 邮箱地址 |
| `RETRY_DELAY_MS` | 5000 | 重试延迟（毫秒） |
| `MAX_RETRIES` | 999999 | 最大重试次数 |
| `MINE_INTERVAL_MS` | 0 | 挖矿间隔（0=连续） |
| `LOG_LEVEL` | info | 日志级别（debug/info/warn/error） |

---

## 🔧 常用命令

### 挖矿控制

```bash
# 启动挖矿
docker-compose up -d

# 停止挖矿
docker-compose stop

# 重启挖矿
docker-compose restart

# 完全停止
docker-compose down
```

### 日志查看

```bash
# 实时查看日志
docker-compose logs -f

# 查看最近 50 条日志
docker-compose logs --tail=50

# 统计已挖代币数量
docker-compose logs | grep "代币 #" | wc -l
```

### 容器管理

```bash
# 查看容器状态
docker-compose ps

# 查看容器资源使用
docker stats rpow2-miner

# 进入容器 Shell
docker-compose exec rpow2-miner sh
```

### 使用 Make 命令

```bash
make build      # 构建镜像
make start      # 启动挖矿
make stop       # 停止挖矿
make restart    # 重启挖矿
make logs       # 查看日志
make status     # 查看状态
make clean      # 清理容器和镜像
make shell      # 进入容器
```

---

## ⚠️ 常见问题

### Q1: 启动后显示 "获取挑战失败: 400"

**原因**: Cookie 格式错误或 Cookie 过期

**解决**:
- 检查 Cookie 格式：必须包含 `rpow_session=` 前缀
- 重新登录 RPOW2 获取新的 Cookie
- 更新 `.env` 文件
- 重启：`docker-compose restart`

### Q2: Cookie 过期怎么办？

**症状**: 日志显示 "UNAUTHORIZED" 或 "会话已过期"

**解决**:
1. 重新访问 https://rpow2.com
2. 重新登录
3. 获取新的 Cookie
4. 更新 `.env` 文件
5. 重启容器

### Q3: 挖矿速度太慢

**可能原因**:
- 难度太高（服务器端配置）
- 容器资源限制过低

**解决**:
- 检查服务器 `DIFFICULTY_BITS` 配置
- 增加 Docker 容器的 CPU 限制：
  ```yaml
  deploy:
    resources:
      limits:
        cpus: '2'  # 增加到 2 核
  ```

### Q4: 遇到网络错误怎么办？

**症状**: 日志显示 "fetch failed" 或 "500 错误"

**说明**: 这是正常的，程序会自动重试

**自动恢复机制**:
- 程序使用指数退避策略自动重试
- 延迟时间：5s → 10s → 15s → 20s → ... → 60s
- 最大重试次数：999,999 次

无需手动干预！

### Q5: 如何查看已挖到的代币？

**方法一**：查看日志统计

```bash
docker-compose logs | grep "代币 #" | wc -l
```

**方法二**：查看详细列表

```bash
docker-compose logs | grep "代币 #"
```

**方法三**：在 RPOW2 网站查看

访问 https://rpow2.com/#/wallet 查看钱包余额

---

## 📊 监控和维护

### 定期检查

建议每天检查一次运行状态：

```bash
# 查看容器状态
docker-compose ps

# 查看最近日志
docker-compose logs --tail=50
```

### Cookie 更新

Session Cookie 通常在 24-48 小时后过期，建议每 2-3 天更新一次。

### 日志轮转

程序已配置自动日志轮转：
- 每个日志文件最大 10MB
- 保留最近 3 个日志文件
- 最多占用 30MB 磁盘空间

---

## 🔒 安全建议

- ⚠️ 不要在公共仓库提交 `.env` 文件
- ⚠️ 妥善保管 Session Cookie，避免泄露
- ⚠️ 不要使用未知的 RPOW2 服务器
- ⚠️ 定期更新 Cookie

---

## 📚 文档说明

| 文件 | 说明 |
|------|------|
| `README.md` | 详细使用文档 |
| `AUTH_GUIDE.md` | 认证获取指南 |
| `ERROR_HANDLING.md` | 错误处理说明 |
| `FILES.md` | 项目文件说明 |
| `STATUS_REPORT.md` | 挖矿状态报告示例 |

---

## 🎯 预期性能

| 难度 | 平均耗时 | 预计速度 |
|------|---------|---------|
| 26 bits | ~23 秒 | ~3,800 代币/天 |
| 27 bits | ~46 秒 | ~1,900 代币/天 |
| 28 bits | ~92 秒 | ~950 代币/天 |

实际速度取决于：
- 服务器难度配置
- 容器 CPU 性能
- 网络稳定性

---

## 🆘 获取帮助

如果遇到问题：

1. 查看 `ERROR_HANDLING.md` 了解错误处理机制
2. 查看日志：`docker-compose logs --tail=100`
3. 访问 RPOW2 官网：https://rpow2.com
4. 查看项目 Issues：https://github.com/frkrueger/rpow/issues

---

## ✅ 检查清单

启动挖矿前，请确认：

- [ ] 已安装 Docker 和 Docker Compose
- [ ] 已配置 `.env` 文件
- [ ] 已获取有效的 Session Cookie
- [ ] 网络连接正常
- [ ] 有足够的磁盘空间（建议 1GB+）

---

## 🎉 开始挖矿吧！

配置完成后，运行以下命令开始挖矿：

```bash
cd rpow2-miner
docker-compose up -d
docker-compose logs -f
```

祝你挖矿愉快！⛏️💰
