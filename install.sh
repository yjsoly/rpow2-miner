#!/bin/bash

# RPOW2 挖矿程序 - 一键安装脚本

set -e

echo "======================================"
echo "  RPOW2 挖矿程序 - 一键安装"
echo "======================================"
echo ""

# 颜色定义
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
RED='\033[0;31m'
NC='\033[0m' # No Color

# 检查 Docker
echo -e "${YELLOW}[1/5]${NC} 检查 Docker..."
if ! command -v docker &> /dev/null; then
    echo -e "${RED}❌ 错误: Docker 未安装${NC}"
    echo "请先安装 Docker: https://docs.docker.com/get-docker/"
    exit 1
fi
echo -e "${GREEN}✓${NC} Docker 已安装: $(docker --version)"
echo ""

# 检查 Docker Compose
echo -e "${YELLOW}[2/5]${NC} 检查 Docker Compose..."
if ! docker compose version &> /dev/null && ! docker-compose version &> /dev/null; then
    echo -e "${RED}❌ 错误: Docker Compose 未安装${NC}"
    echo "请先安装 Docker Compose"
    exit 1
fi
echo -e "${GREEN}✓${NC} Docker Compose 已安装"
echo ""

# 检查 .env 文件
echo -e "${YELLOW}[3/5]${NC} 检查配置文件..."
if [ ! -f ".env" ]; then
    echo "未找到 .env 文件，正在创建..."
    cp .env.example .env
    echo -e "${GREEN}✓${NC} 已创建 .env 文件"
    echo ""
    echo "========================================"
    echo "  重要：请配置 Session Cookie！"
    echo "========================================"
    echo ""
    echo "获取 Session Cookie 的步骤："
    echo "1. 访问 https://rpow2.com/#/login"
    echo "2. 输入邮箱并完成登录"
    echo "3. 按 F12 打开开发者工具"
    echo "4. 切换到 'Application' 标签"
    echo "5. Cookies → https://rpow2.com"
    echo "6. 复制 'rpow_session' 的值"
    echo ""
    read -p "是否现在配置 Cookie? (y/n) " -n 1 -r
    echo ""
    if [[ $REPLY =~ ^[Yy]$ ]]; then
        read -p "请粘贴你的 Session Cookie 值: " cookie
        sed -i "s/RPOW_SESSION_COOKIE=rpow_session=请在这里粘贴你的Cookie值/RPOW_SESSION_COOKIE=rpow_session=$cookie/" .env
        echo -e "${GREEN}✓${NC} Cookie 已保存"
    else
        echo ""
        echo -e "${YELLOW}请稍后手动编辑 .env 文件配置 Cookie${NC}"
        echo "运行: nano .env"
    fi
else
    echo -e "${GREEN}✓${NC} .env 文件已存在"
fi
echo ""

# 验证配置
echo -e "${YELLOW}[4/5]${NC} 验证配置..."
if grep -q "请在这里粘贴你的Cookie值" .env; then
    echo -e "${RED}❌ 错误: .env 文件中的 Cookie 未配置${NC}"
    echo "请编辑 .env 文件配置 RPOW_SESSION_COOKIE"
    exit 1
fi
echo -e "${GREEN}✓${NC} 配置验证通过"
echo ""

# 构建镜像
echo -e "${YELLOW}[5/5]${NC} 构建 Docker 镜像..."
if command -v docker-compose &> /dev/null; then
    docker-compose build
else
    docker compose build
fi
echo ""

# 完成
echo "======================================"
echo -e "${GREEN}✓ 安装完成！${NC}"
echo "======================================"
echo ""
echo "下一步操作："
echo ""
echo "启动挖矿："
echo "  docker-compose up -d"
echo ""
echo "查看日志："
echo "  docker-compose logs -f"
echo ""
echo "停止挖矿："
echo "  docker-compose stop"
echo ""
echo "完整文档："
echo "  cat DEPLOYMENT_GUIDE.md"
echo ""
echo "======================================"
