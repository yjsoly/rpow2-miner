# RPOW2 挖矿程序 - 分享指南

## 📦 包文件信息

**文件名**: `rpow2-miner-v1.0.0.tar.gz`
**大小**: 20KB
**版本**: v1.0.0

---

## 🚀 给其他人的使用说明

### 方式一：通过文件分享

**步骤 1：发送文件**

将 `rpow2-miner-v1.0.0.tar.gz` 发送给对方。

**步骤 2：对方安装**

对方在自己的电脑上运行：

```bash
# 1. 解压
tar -xzf rpow2-miner-v1.0.0.tar.gz
cd rpow2-miner

# 2. 安装
chmod +x install.sh
./install.sh

# 3. 配置 Cookie
# 按照脚本提示，粘贴你的 Session Cookie

# 4. 启动挖矿
docker-compose up -d

# 5. 查看日志
docker-compose logs -f
```

---

### 方式二：通过代码仓库分享

#### 1. 创建 GitHub 仓库

```bash
git init
git add .
git commit -m "Initial commit: RPOW2 挖矿程序 v1.0.0"
git branch -M main
git remote add origin https://github.com/你的用户名/rpow2-miner.git
git push -u origin main
```

#### 2. 对方使用

```bash
# 克隆仓库
git clone https://github.com/你的用户名/rpow2-miner.git
cd rpow2-miner

# 安装和配置
chmod +x install.sh
./install.sh
docker-compose up -d
```

---

### 方式三：通过网盘分享

支持的网盘：
- 百度网盘
- 蓝奏云
- Google Drive
- Dropbox
- OneDrive

分享后，对方下载并按照"方式一"的步骤操作。

---

## 📋 对方需要满足的条件

### 系统要求

- **操作系统**：Linux, macOS, Windows (需要 WSL2)
- **Docker**：>= 20.10
- **Docker Compose**：>= 2.0
- **网络**：稳定的互联网连接
- **磁盘空间**：至少 500MB

### 安装 Docker（如果未安装）

**Linux**：
```bash
curl -fsSL https://get.docker.com -o get-docker.sh
sudo sh get-docker.sh
```

**macOS**：
```bash
# 使用 Homebrew
brew install --cask docker

# 或下载 Docker Desktop
# https://www.docker.com/products/docker-desktop
```

**Windows**：
```bash
# 下载 Docker Desktop for Windows
# https://www.docker.com/products/docker-desktop
```

---

## 🎯 对方需要配置的内容

### 1. Session Cookie（必需）

对方需要：
1. 访问 https://rpow2.com/#/login
2. 输入自己的邮箱并登录
3. 按 `F12` 打开开发者工具
4. 切换到 "Application" 标签
5. Cookies → https://rpow2.com
6. 复制 `rpow_session` 的值
7. 在安装脚本中粘贴这个值

### 2. 挖矿配置（可选）

在 `.env` 文件中可以调整：

```env
RETRY_DELAY_MS=5000      # 重试延迟
MAX_RETRIES=999999       # 最大重试次数
MINE_INTERVAL_MS=0       # 挖矿间隔
LOG_LEVEL=info           # 日志级别
```

---

## 📚 对方可用的文档

打包包中包含以下文档：

| 文档 | 用途 |
|------|------|
| `QUICKSTART.md` | 快速开始指南（5 分钟上手） |
| `DEPLOYMENT_GUIDE.md` | 详细部署指南（完整文档） |
| `AUTH_GUIDE.md` | 认证获取指南（如何获取 Cookie） |
| `ERROR_HANDLING.md` | 错误处理说明（遇到问题查看） |
| `FILES.md` | 项目文件说明 |

建议先阅读 `QUICKSTART.md`，有问题再查看其他文档。

---

## ⚠️ 重要提示

### 给对方的提醒

1. **Cookie 有效期**：24-48 小时，需要定期更新
2. **安全警告**：
   - 不要分享自己的 Cookie
   - 不要在公共仓库提交 `.env` 文件
   - 使用自己的 RPOW2 账号

3. **法律风险**：
   - 了解当地关于加密货币挖矿的法律
   - 遵守 RPOW2 的使用条款

### 给你（分享者）的提醒

1. **不要包含敏感信息**：
   - ✅ 已排除 `.env` 文件
   - ✅ 不包含真实 Cookie
   - ✅ 不包含个人配置

2. **版本管理**：
   - 建议为每次更新创建新版本
   - 格式：`rpow2-miner-v1.0.0.tar.gz`
   - 下次更新：`rpow2-miner-v1.1.0.tar.gz`

3. **测试分享**：
   - 在分享前，自己先解压测试一次
   - 确保所有文件完整
   - 确保安装脚本正常工作

---

## 🔍 验证打包内容

在分享前，验证打包内容：

```bash
# 查看打包文件列表
tar -tzf rpow2-miner-v1.0.0.tar.gz

# 解压测试
mkdir test && cd test
tar -xzf ../rpow2-miner-v1.0.0.tar.gz

# 查看文件清单
cat MANIFEST.txt
cat VERSION.txt

# 清理
cd .. && rm -rf test
```

---

## 📞 给对方的技术支持

如果对方遇到问题：

1. **查看文档**
   - `ERROR_HANDLING.md` - 错误处理
   - `DEPLOYMENT_GUIDE.md` - 部署指南

2. **查看日志**
   ```bash
   docker-compose logs --tail=50
   ```

3. **检查容器状态**
   ```bash
   docker-compose ps
   ```

4. **重新安装**
   ```bash
   docker-compose down
   ./install.sh
   docker-compose up -d
   ```

---

## 🎉 分享清单

在分享前，确认以下项目：

- [ ] 包文件已创建：`rpow2-miner-v1.0.0.tar.gz`
- [ ] 文件大小合理（约 20KB）
- [ ] 已验证打包内容完整
- [ ] 已测试安装流程
- [ ] 已准备使用说明
- [ ] 已准备好技术支持

---

## 📤 分享方式示例

### 示例 1：通过微信/QQ/邮件分享

```
你好！这是 RPOW2 挖矿程序，可以自动挖掘代币。

使用方法：
1. 解压文件：tar -xzf rpow2-miner-v1.0.0.tar.gz
2. 进入目录：cd rpow2-miner
3. 运行安装：./install.sh
4. 配置 Cookie（按照脚本提示）
5. 启动挖矿：docker-compose up -d

详细文档请查看 DEPLOYMENT_GUIDE.md

祝挖矿愉快！
```

### 示例 2：通过 GitHub 分享

创建 README.md：

```markdown
# RPOW2 自动挖矿程序

## 快速开始

```bash
git clone https://github.com/你的用户名/rpow2-miner.git
cd rpow2-miner
./install.sh
docker-compose up -d
```

## 文档

- [快速开始](QUICKSTART.md)
- [部署指南](DEPLOYMENT_GUIDE.md)
- [认证指南](AUTH_GUIDE.md)
```

---

**分享愉快！** 🎉
