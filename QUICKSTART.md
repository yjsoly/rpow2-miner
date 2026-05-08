# RPOW2 挖矿程序

基于 Hashcash (SHA-256) 工作量证明的自动挖矿机器人。

---

## ⚡ 5 秒快速开始

```bash
# 1. 解压
tar -xzf rpow2-miner-v1.0.0.tar.gz
cd rpow2-miner

# 2. 安装
chmod +x install.sh
./install.sh

# 3. 启动
docker-compose up -d

# 4. 查看日志
docker-compose logs -f
```

---

## 📦 特性

- ✅ Docker 容器化部署
- ✅ 自动错误恢复
- ✅ 24/7 自动运行
- ✅ 智能重试机制
- ✅ 详细日志记录
- ✅ 一键安装脚本

---

## 🔧 配置

复制配置模板：

```bash
cp .env.example .env
```

编辑 `.env` 文件，配置 Session Cookie：

```env
RPOW_SERVER_URL=https://api.rpow2.com
RPOW_SESSION_COOKIE=rpow_session=你的Cookie值
```

**如何获取 Cookie？**

1. 访问 https://rpow2.com/#/login
2. 登录你的邮箱
3. 按 `F12` → Application → Cookies → 复制 `rpow_session`

---

## 📊 常用命令

| 命令 | 说明 |
|------|------|
| `docker-compose up -d` | 启动挖矿 |
| `docker-compose logs -f` | 查看日志 |
| `docker-compose stop` | 停止挖矿 |
| `docker-compose restart` | 重启挖矿 |
| `docker-compose ps` | 查看状态 |

---

## ⚠️ 重要提示

**Cookie 有效期**：24-48 小时

过期后需要：
1. 重新登录 https://rpow2.com
2. 获取新的 Cookie
3. 更新 `.env` 文件
4. 重启：`docker-compose restart`

---

## 📚 文档

| 文档 | 说明 |
|------|------|
| `DEPLOYMENT_GUIDE.md` | 详细部署指南 |
| `AUTH_GUIDE.md` | 认证获取指南 |
| `ERROR_HANDLING.md` | 错误处理说明 |
| `FILES.md` | 项目文件说明 |

---

## 🎯 性能

| 难度 | 耗时 | 速度 |
|------|------|------|
| 26 bits | ~23 秒 | ~3,800/天 |
| 27 bits | ~46 秒 | ~1,900/天 |

---

## 🆘 常见问题

**Q: Cookie 过期怎么办？**

A: 重新登录 RPOW2 网站，获取新的 Cookie，更新 `.env` 文件，重启容器。

**Q: 遇到网络错误？**

A: 程序会自动重试，无需手动干预。

**Q: 如何查看已挖到的代币？**

A: 运行 `docker-compose logs | grep "代币 #"` 或访问 https://rpow2.com/#/wallet

---

## 🔗 相关链接

- RPOW2 官网: https://rpow2.com
- RPOW2 GitHub: https://github.com/frkrueger/rpow

---

**开始挖矿吧！** ⛏️💰
