#!/bin/bash

# RPOW2 挖矿程序快速启动脚本

set -e

echo "================================"
echo "  RPOW2 Docker 挖矿程序"
echo "================================"
echo ""

# 检查 Docker 是否安装
if ! command -v docker &> /dev/null; then
    echo "❌ 错误: Docker 未安装"
    echo "请先安装 Docker: https://docs.docker.com/get-docker/"
    exit 1
fi

# 检查 Docker Compose 是否可用
if ! docker compose version &> /dev/null && ! docker-compose version &> /dev/null; then
    echo "❌ 错误: Docker Compose 未安装"
    echo "请先安装 Docker Compose"
    exit 1
fi

# 检查必需的环境变量
if [ -z "$RPOW_SERVER_URL" ]; then
    echo "⚠️  警告: RPOW_SERVER_URL 未设置"
    echo "请编辑 docker-compose.yml 文件配置服务器地址"
    echo ""
fi

if [ -z "$RPOW_EMAIL" ] && [ -z "$RPOW_SESSION_COOKIE" ]; then
    echo "⚠️  警告: 未设置 RPOW_EMAIL 或 RPOW_SESSION_COOKIE"
    echo "请编辑 docker-compose.yml 文件配置登录凭证"
    echo ""
fi

# 显示配置
echo "当前配置:"
echo "  - 服务器: ${RPOW_SERVER_URL:-未配置}"
echo "  - 邮箱:   ${RPOW_EMAIL:-未配置}"
echo "  - 日志级别: ${LOG_LEVEL:-info}"
echo ""

# 询问是否继续
read -p "是否继续启动挖矿程序? (y/n) " -n 1 -r
echo ""
if [[ ! $REPLY =~ ^[Yy]$ ]]; then
    echo "已取消启动"
    exit 0
fi

# 构建镜像
echo "📦 构建 Docker 镜像..."
if command -v docker-compose &> /dev/null; then
    docker-compose build
else
    docker compose build
fi

# 启动容器
echo "🚀 启动挖矿程序..."
if command -v docker-compose &> /dev/null; then
    docker-compose up -d
else
    docker compose up -d
fi

echo ""
echo "✅ 挖矿程序已启动!"
echo ""
echo "查看日志:"
if command -v docker-compose &> /dev/null; then
    echo "  docker-compose logs -f"
else
    echo "  docker compose logs -f"
fi

echo ""
echo "停止挖矿:"
if command -v docker-compose &> /dev/null; then
    echo "  docker-compose down"
else
    echo "  docker compose down"
fi

echo ""
echo "容器状态:"
if command -v docker-compose &> /dev/null; then
    docker-compose ps
else
    docker compose ps
fi
