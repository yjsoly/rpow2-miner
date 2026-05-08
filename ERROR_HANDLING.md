# RPOW2 挖矿程序 - 自动错误处理说明

## ✅ 程序内置的自动恢复机制

挖矿程序已经设计了完善的错误处理和自动恢复功能，可以应对各种网络问题和服务中断。

---

## 🔧 自动处理的各种错误

### 1. 网络连接错误

**错误类型**：
- `fetch failed` - 网络连接中断
- `ECONNRESET` - 连接被重置
- `ETIMEDOUT` - 连接超时

**处理方式**：
```
检测到错误 → 记录日志 → 等待 5-20 秒 → 自动重试
```

**示例**：
```
[ERROR] ❌ 错误 #1: fetch failed
[WARN] 🔄 5s 后重试...
[INFO] 📋 请求挑战...  ✅ 成功恢复
```

### 2. 服务器错误 (5xx)

**错误类型**：
- `500 Internal Server Error` - 服务器内部错误
- `502 Bad Gateway` - 网关错误
- `503 Service Unavailable` - 服务不可用

**处理方式**：
```
检测到错误 → 记录日志 → 指数退避重试
延迟时间: 5s → 10s → 15s → 20s → ... → 最大 60s
```

**示例**：
```
[ERROR] ❌ 错误 #1: 获取挑战失败: 500 {}
[WARN] 🔄 5s 后重试...
[ERROR] ❌ 错误 #2: fetch failed
[WARN] 🔄 10s 后重试...
[ERROR] ❌ 错误 #3: 获取挑战失败: 500 {}
[WARN] 🔄 15s 后重试...
[INFO] 📋 收到挑战 {"id":"...","bits":26}  ✅ 成功恢复
```

### 3. 认证过期

**错误类型**：
- `UNAUTHORIZED` - 未授权
- `login required` - 需要重新登录

**处理方式**：
```
检测到会话过期 → 自动重新登录 → 继续挖矿
```

**限制**：仅在使用邮箱登录方式时支持自动重新登录
**注意**：如果使用 Session Cookie，需要手动更新 Cookie

### 4. 提交失败

**错误类型**：
- `铸造失败: 500` - 代币提交时服务器错误
- `Challenge expired` - 挑战已过期

**处理方式**：
```
放弃当前挑战 → 重新请求新挑战 → 继续挖矿
```

---

## 🔄 重试策略详情

### 指数退避算法

程序使用**指数退避策略**，避免在服务器故障时频繁请求：

| 错误次数 | 延迟时间 |
|---------|---------|
| 1       | 5 秒    |
| 2       | 10 秒   |
| 3       | 15 秒   |
| 4       | 20 秒   |
| 5       | 25 秒   |
| ...     | ...     |
| 最大    | 60 秒   |

### 最大重试次数

- **默认设置**：`MAX_RETRIES = 999999`
- **连续错误阈值**：10 次连续错误后会重启会话

### 退出条件

程序仅在以下情况下才会停止：

1. **代币供应耗尽**
   ```
   [INFO] 🏁 Supply habis! Total: 21,000,000
   ```

2. **Cookie 过期且无法重新登录**
   ```
   [ERROR] 🔒 Session expired!
   [ERROR] 无法自动重新登录
   ```

3. **达到最大重试次数**
   ```
   [ERROR] 💀 Terlalu banyak error
   ```

4. **手动停止**（`docker-compose stop`）

---

## 📊 实际运行示例

### 场景 1：服务器临时故障

```
[INFO] 🎉 代币 #2 铸造成功!
[INFO] 📋 请求挑战...
[ERROR] ❌ 错误 #1: 获取挑战失败: 500 {}
[WARN] 🔄 5s 后重试...
[ERROR] ❌ 错误 #2: fetch failed
[WARN] 🔄 10s 后重试...
[INFO] 📋 收到挑战 {"id":"20d3d07f...","bits":26}  ✅ 服务器恢复
[INFO] ⛏️  开始挖矿... 难度=26 bits
[INFO] ✅ 找到解! nonce=9018276 耗时=16.6s
[INFO] 🎉 代币 #3 铸造成功!  ✅ 继续挖矿
```

### 场景 2：提交失败但继续挖矿

```
[INFO] ✅ 找到解! nonce=2428676 耗时=4.5s
[INFO] 📤 提交解决方案...
[ERROR] ❌ 错误 #1: 铸造失败: 500 {}  ⚠️ 提交失败
[WARN] 🔄 5s 后重试...
[INFO] 📋 请求挑战...  ✅ 请求新挑战
[INFO] 📋 收到挑战 {"id":"c598114a...","bits":26}
[INFO] ⛏️  开始挖矿... 难度=26 bits  ✅ 继续挖下一个
```

---

## 🔍 监控挖矿状态

### 查看实时日志

```bash
cd /workspace
docker-compose logs -f
```

### 查看容器状态

```bash
docker-compose ps
```

输出示例：
```
NAME          STATUS
rpow2-miner   Up 2 hours (healthy)
```

### 统计已挖代币数量

```bash
docker-compose logs | grep "代币 #" | tail -10
```

---

## ⚙️ 配置参数调整

### 增加重试次数

编辑 `/workspace/.env`：

```env
# 增加最大重试次数
MAX_RETRIES=999999
```

### 调整重试延迟

```env
# 增加重试延迟（毫秒）
RETRY_DELAY_MS=10000  # 从 5 秒改为 10 秒
```

### 添加挖矿间隔

```env
# 每次成功后等待一段时间（毫秒）
MINE_INTERVAL_MS=5000  # 等待 5 秒后再挖下一个
```

### 减少日志输出

```env
# 只显示重要信息
LOG_LEVEL=info  # 或 warn/error
```

---

## 🛡️ 容器自动重启

即使 Docker 容器崩溃，`docker-compose.yml` 中配置了：

```yaml
restart: unless-stopped
```

这意味着：
- 容器意外退出后，Docker 会自动重启
- 只有手动 `docker-compose stop` 才会停止
- 系统重启后，容器会自动启动

---

## 📝 故障恢复检查清单

### 如果程序长时间没有响应

1. **检查容器状态**
   ```bash
   docker-compose ps
   ```

2. **查看最近日志**
   ```bash
   docker-compose logs --tail=100
   ```

3. **如果容器停止了，重新启动**
   ```bash
   docker-compose up -d
   ```

### 如果一直重试但无法恢复

1. **检查网络连接**
   ```bash
   curl https://api.rpow2.com/challenge
   ```

2. **检查 Cookie 是否过期**
   - 访问 https://rpow2.com
   - 查看是否能正常登录

3. **更新 Cookie（如果已过期）**
   - 编辑 `/workspace/.env`
   - 替换 `RPOW_SESSION_COOKIE` 的值
   - 重启：`docker-compose restart`

### 如果遇到未知错误

1. **查看完整日志**
   ```bash
   docker-compose logs --tail=200
   ```

2. **重启容器**
   ```bash
   docker-compose restart
   ```

3. **如果问题持续，重新构建**
   ```bash
   docker-compose down
   docker-compose build --no-cache
   docker-compose up -d
   ```

---

## 🎯 最佳实践

### 1. 定期检查日志

建议每天查看一次日志，确认程序正常运行：

```bash
docker-compose logs --since 24h | tail -50
```

### 2. 监控 Cookie 过期

Session Cookie 通常在 24-48 小时后过期。

**解决方案**：
- 设置提醒，定期更新 Cookie
- 或者部署自己的 RPOW2 服务器（支持邮箱自动登录）

### 3. 配置日志轮转

`docker-compose.yml` 中已经配置了日志轮转：

```yaml
logging:
  driver: "json-file"
  options:
    max-size: "10m"  # 每个日志文件最大 10MB
    max-file: "3"    # 保留最近 3 个日志文件
```

这意味着最多占用 30MB 磁盘空间。

### 4. 使用监控工具（可选）

可以配置外部监控工具（如 Prometheus + Grafana）监控：
- 容器运行状态
- 代币挖掘数量
- 错误频率

---

## ✅ 总结

**程序可以自动处理的错误**：
- ✅ 网络连接中断
- ✅ 服务器临时故障（500, 502, 503）
- ✅ 提交失败
- ✅ 连接超时
- ✅ 偶尔的网络波动

**需要手动干预的情况**：
- ⚠️ Session Cookie 过期（需要更新 Cookie）
- ⚠️ 服务器永久下线（需要更新 API 地址）
- ⚠️ 代码 Bug（需要重新构建镜像）

---

**放心！程序已经设计得非常健壮，可以自动处理绝大多数错误情况！** 🎉
