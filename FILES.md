# 项目文件说明

## 📁 项目结构

```
rpow2-miner/
├── Dockerfile              # Docker 镜像构建文件
├── docker-compose.yml      # Docker Compose 编排配置
├── miner.ts                # 核心挖矿程序 (TypeScript)
├── package.json            # Node.js 项目配置
├── .dockerignore           # Docker 构建忽略文件
├── .env.example            # 环境变量配置示例
├── Makefile                # 常用命令快捷方式
├── start.sh                # 快速启动脚本
├── README.md               # 详细使用文档
└── FILES.md                # 本文件
```

---

## 📄 文件说明

| 文件 | 大小 | 说明 |
|------|------|------|
| `Dockerfile` | 835 字节 | 基于 Node.js 22 Alpine 的轻量级镜像，包含健康检查和资源限制 |
| `docker-compose.yml` | 972 字节 | Docker Compose 配置，定义服务、环境变量和资源限制 |
| `miner.ts` | 12 KB | 核心挖矿逻辑，包含认证、挖矿、重试等所有功能 |
| `package.json` | 465 字节 | Node.js 项目配置，定义脚本和依赖要求 |
| `.dockerignore` | 390 字节 | Docker 构建时忽略的文件列表，优化镜像大小 |
| `.env.example` | 1.6 KB | 环境变量配置模板，包含所有可用参数说明 |
| `Makefile` | 1.4 KB | Make 命令快捷方式，简化常用操作 |
| `start.sh` | 2.2 KB | Bash 启动脚本，自动检查依赖并启动挖矿 |
| `README.md` | 8.5 KB | 详细使用文档，包含安装、配置、使用和常见问题 |

---

## 🚀 快速开始

### 方法一：使用 Make（推荐）

```bash
# 构建镜像
make build

# 启动挖矿
make start

# 查看日志
make logs

# 停止挖矿
make stop
```

### 方法二：使用 Docker Compose

```bash
# 构建并启动
docker-compose up -d

# 查看日志
docker-compose logs -f

# 停止
docker-compose down
```

### 方法三：使用启动脚本

```bash
./start.sh
```

---

## ⚙️ 配置步骤

1. **复制环境变量文件**
   ```bash
   cp .env.example .env
   ```

2. **编辑 .env 文件**
   ```bash
   nano .env
   ```

   修改以下必需配置：
   ```env
   RPOW_SERVER_URL=https://your-rpow2-server.com
   RPOW_EMAIL=your-email@example.com
   ```

3. **启动挖矿**
   ```bash
   make start
   ```

---

## 🔧 环境变量

### 必需配置

| 变量 | 说明 | 示例 |
|------|------|------|
| `RPOW_SERVER_URL` | RPOW2 服务器地址 | `https://rpow2.com` |
| `RPOW_EMAIL` 或 `RPOW_SESSION_COOKIE` | 认证凭证（二选一） | `user@example.com` |

### 可选配置

| 变量 | 默认值 | 说明 |
|------|--------|------|
| `RETRY_DELAY_MS` | 5000 | 重试延迟（毫秒） |
| `MAX_RETRIES` | 999999 | 最大重试次数 |
| `MINE_INTERVAL_MS` | 0 | 挖矿间隔（0=连续） |
| `LOG_LEVEL` | info | 日志级别 |

---

## 📊 监控与维护

### 查看状态

```bash
# 容器状态
docker-compose ps

# 实时日志
docker-compose logs -f

# 最近 100 条日志
docker-compose logs --tail=100

```

### 资源使用

```bash
# 查看容器资源使用
docker stats rpow2-miner
```

---

## 🛠️ 故障排查

### 常见问题

1. **登录失败**
   - 检查 `RPOW_EMAIL` 或 `RPOW_SESSION_COOKIE` 是否正确
   - 确认服务器是否启用了 `RPOW_TEST_INBOX=true`（邮箱方式）

2. **连接失败**
   - 检查 `RPOW_SERVER_URL` 是否可访问
   - 确认服务器是否在线

3. **挖矿速度慢**
   - 检查服务器 `DIFFICULTY_BITS` 配置
   - 增加 Docker 容器的 CPU 限制

---

## 🔒 安全建议

- ⚠️ 不要在公共仓库提交 `.env` 文件
- ⚠️ 生产环境建议使用 `RPOW_SESSION_COOKIE` 而非邮箱登录
- ⚠️ 妥善保管 Session Cookie，避免泄露
- ⚠️ 定期更新 Docker 镜像获取安全补丁

---

## 📞 支持

如有问题，请查看 [README.md](README.md) 中的"常见问题"部分，或访问：
- [RPOW2 官网](https://rpow2.com)
- [GitHub Issues](https://github.com/frkrueger/rpow/issues)
