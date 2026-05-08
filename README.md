# RPOW2 自动挖矿程序

![Version](https://img.shields.io/badge/version-v1.0.0-blue)
![License](https://img.shields.io/badge/license-MIT-green)
![Docker](https://img.shields.io/badge/docker-supported-blue)

基于 Hashcash (SHA-256) 工作量证明的自动挖矿机器人，支持 24/7 自动运行。

---

## ⚡ 5 秒快速开始

```bash
git clone https://github.com/yjsoly/rpow2-miner.git
cd rpow2-miner

# 一键安装
chmod +x install.sh && ./install.sh

# 启动挖矿
docker-compose up -d

# 查看日志
docker-compose logs -f
```

---

## ✨ 特性

- 🐳 **Docker 容器化** - 一键部署，跨平台支持
- 🔄 **自动恢复** - 智能错误处理，自动重试
- ⚡ **高性能** - 优化的 SHA-256 哈希计算
- 📊 **详细日志** - 实时监控挖矿进度
- 🛡️ **安全可靠** - Cookie 认证，自动管理会话
- 📚 **完整文档** - 详细的使用指南和故障排查

---

## 📋 前置要求

- Docker (>= 20.10)
- Docker Compose (>= 2.0)
- RPOW2 账号（邮箱）

---

## 🚀 详细部署

### 1. 克隆仓库

```bash
git clone https://github.com/yjsoly/rpow2-miner.git
cd rpow2-miner
```

### 2. 配置 Session Cookie

复制配置模板：

```bash
cp .env.example .env
```

编辑 `.env` 文件，配置 Session Cookie：

```env
RPOW_SERVER_URL=https://api.rpow2.com
RPOW_SESSION_COOKIE=rpow_session=你的Cookie值
```

**如何获取 Cookie**：
1. 访问 https://rpow2.com/#/login
2. 输入邮箱并登录
3. 按 `F12` → Application → Cookies → 复制 `rpow_session`

### 3. 启动挖矿

```bash
docker-compose up -d
docker-compose logs -f
```

---

## 📖 文档

| 文档 | 说明 |
|------|------|
| [QUICKSTART.md](QUICKSTART.md) | 5 秒快速开始 |
| [DEPLOYMENT_GUIDE.md](DEPLOYMENT_GUIDE.md) | 详细部署指南 |
| [AUTH_GUIDE.md](AUTH_GUIDE.md) | 认证获取指南 |
| [ERROR_HANDLING.md](ERROR_HANDLING.md) | 错误处理说明 |
| [FILES.md](FILES.md) | 项目文件说明 |

---

## 🔧 常用命令

```bash
# 启动挖矿
docker-compose up -d

# 查看日志
docker-compose logs -f

# 停止挖矿
docker-compose stop

# 重启挖矿
docker-compose restart

# 统计已挖代币
docker-compose logs | grep "代币 #" | wc -l

# 查看容器状态
docker-compose ps
```

---

## ⚠️ 重要提示

**Cookie 有效期**：24-48 小时

过期后需要：
1. 重新登录 https://rpow2.com
2. 获取新的 Cookie
3. 更新 `.env` 文件
4. 重启：`docker-compose restart`

---

## 📊 性能

| 难度 | 平均耗时 | 预计速度 |
|------|---------|---------|
| 26 bits | ~23 秒 | ~3,800 代币/天 |
| 27 bits | ~46 秒 | ~1,900 代币/天 |
| 28 bits | ~92 秒 | ~950 代币/天 |

---

## 🆘 常见问题

### Q: Cookie 过期怎么办？

A: 重新登录 RPOW2 网站，获取新的 Cookie，更新 `.env` 文件，重启容器。

### Q: 遇到网络错误？

A: 程序会自动重试，使用指数退避策略，无需手动干预。

### Q: 如何查看已挖到的代币？

A: 运行 `docker-compose logs | grep "代币 #"` 或访问 https://rpow2.com/#/wallet

更多问题请查看 [ERROR_HANDLING.md](ERROR_HANDLING.md)

---

## 📦 下载打包版本

如果你不想使用 Git，也可以下载打包版本：

访问 [Release](https://github.com/yjsoly/rpow2-miner/releases) 下载最新版本。

---

## 🔗 相关链接

- [RPOW2 官网](https://rpow2.com)
- [RPOW2 GitHub](https://github.com/frkrueger/rpow)
- [RPOW 原始项目](https://github.com/deosai/rpow)

---

## 📝 更新日志

### v1.0.0 (2026-05-08)

- ✅ 初始版本发布
- ✅ Docker 容器化部署
- ✅ 一键安装脚本
- ✅ 自动错误恢复机制
- ✅ 完整使用文档

---

## ⚖️ License

MIT License - 详见 [LICENSE](LICENSE)

---

## 🙏 致谢

- RPOW2 原创作者
- Hal Finney 的原始 RPOW 项目
- 开源社区贡献者

---

## 📮 联系方式

- GitHub: [@yjsoly](https://github.com/yjsoly)

---

**开始挖矿吧！** ⛏️💰

如果觉得有用，请给个 ⭐ Star 支持一下！
