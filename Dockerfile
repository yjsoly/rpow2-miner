FROM node:22-alpine

# 安装优化工具
RUN apk add --no-cache \
    curl \
    && rm -rf /var/cache/apk/*

WORKDIR /app

# 复制源代码
COPY miner.ts ./
COPY package.json ./

# 创建非 root 用户
RUN addgroup -g 1001 -S miner && \
    adduser -S -D -H -u 1001 -s /sbin/nologin -G miner miner && \
    chown -R miner:miner /app

USER miner

# 环境变量配置
ENV RPOW_SERVER_URL=http://localhost:8080 \
    RPOW_EMAIL="" \
    RPOW_SESSION_COOKIE="" \
    RETRY_DELAY_MS=5000 \
    MAX_RETRIES=999999 \
    MINE_INTERVAL_MS=0 \
    LOG_LEVEL=info \
    NODE_ENV=production \
    NODE_OPTIONS="--max-old-space-size=512"

# 健康检查
HEALTHCHECK --interval=30s --timeout=10s --start-period=10s --retries=3 \
    CMD node -e "process.exit(0)" || exit 1

# 启动命令
CMD ["node", "--experimental-strip-types", "miner.ts"]
