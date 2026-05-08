#!/bin/bash

# RPOW2 挖矿程序 - 打包脚本

set -e

VERSION="v1.0.0"
PACKAGE_NAME="rpow2-miner-${VERSION}"
OUTPUT_DIR="/workspace/packages"

echo "======================================"
echo "  RPOW2 挖矿程序 - 打包工具"
echo "======================================"
echo ""

# 创建输出目录
mkdir -p "$OUTPUT_DIR"

# 创建临时目录
TEMP_DIR=$(mktemp -d)
echo "创建临时目录: $TEMP_DIR"

# 复制所有需要的文件
echo "复制文件..."
cp -r /workspace/* "$TEMP_DIR/" 2>/dev/null || true

# 删除不需要的文件
echo "清理不需要的文件..."
rm -f "$TEMP_DIR/.env"  # 不要包含实际的 .env 文件
rm -f "$TEMP_DIR/*.tar.gz"
rm -rf "$TEMP_DIR/packages"
rm -f "$TEMP_DIR/package.sh"

# 创建版本信息文件
cat > "$TEMP_DIR/VERSION.txt" << EOF
RPOW2 挖矿程序
版本: ${VERSION}
打包时间: $(date -u +"%Y-%m-%d %H:%M:%S UTC")

包含文件:
- Dockerfile              # Docker 镜像定义
- docker-compose.yml      # Docker Compose 配置
- miner.ts                # 挖矿程序核心代码
- package.json            # Node.js 项目配置
- install.sh              # 一键安装脚本
- start.sh                # 快速启动脚本
- .env.example            # 环境变量配置模板
- Makefile                # 快捷命令
- .dockerignore           # Docker 构建忽略文件

文档:
- QUICKSTART.md           # 快速开始指南
- DEPLOYMENT_GUIDE.md     # 详细部署指南
- AUTH_GUIDE.md           # 认证获取指南
- ERROR_HANDLING.md       # 错误处理说明
- FILES.md                # 项目文件说明

快速开始:
1. tar -xzf ${PACKAGE_NAME}.tar.gz
2. cd ${PACKAGE_NAME}
3. chmod +x install.sh
4. ./install.sh
5. docker-compose up -d

更多信息请查看 DEPLOYMENT_GUIDE.md
EOF

# 创建打包清单
cat > "$TEMP_DIR/MANIFEST.txt" << EOF
RPOW2 挖矿程序文件清单
=========================

核心文件:
- Dockerfile              Docker 镜像定义
- docker-compose.yml      Docker Compose 配置
- miner.ts                挖矿程序 (TypeScript)
- package.json            Node.js 项目配置

脚本文件:
- install.sh              一键安装脚本
- start.sh                快速启动脚本
- Makefile                快捷命令

配置文件:
- .env.example            环境变量配置模板
- .dockerignore           Docker 构建忽略文件

文档文件:
- QUICKSTART.md           快速开始指南
- DEPLOYMENT_GUIDE.md     详细部署指南
- AUTH_GUIDE.md           认证获取指南
- ERROR_HANDLING.md       错误处理说明
- FILES.md                项目文件说明
- VERSION.txt             版本信息
- MANIFEST.txt            文件清单（本文件）

其他:
- README.md               项目说明（旧版）
- STATUS_REPORT.md        状态报告示例
- AUTH_GUIDE.md           认证指南

目录结构:
${PACKAGE_NAME}/
├── Dockerfile
├── docker-compose.yml
├── miner.ts
├── package.json
├── install.sh
├── start.sh
├── Makefile
├── .env.example
├── .dockerignore
├── QUICKSTART.md
├── DEPLOYMENT_GUIDE.md
├── AUTH_GUIDE.md
├── ERROR_HANDLING.md
├── FILES.md
├── VERSION.txt
├── MANIFEST.txt
└── ...
EOF

# 打包
echo "打包文件..."
cd "$TEMP_DIR"
tar -czf "${OUTPUT_DIR}/${PACKAGE_NAME}.tar.gz" *

# 获取文件大小
FILE_SIZE=$(du -h "${OUTPUT_DIR}/${PACKAGE_NAME}.tar.gz" | cut -f1)
FILE_PATH="${OUTPUT_DIR}/${PACKAGE_NAME}.tar.gz"

# 清理临时目录
echo "清理临时目录..."
rm -rf "$TEMP_DIR"

# 完成
echo ""
echo "======================================"
echo -e "\033[0;32m✓ 打包完成！\033[0m"
echo "======================================"
echo ""
echo "包文件: ${FILE_PATH}"
echo "文件大小: ${FILE_SIZE}"
echo ""
echo "分享给其他人："
echo "  1. 将 ${PACKAGE_NAME}.tar.gz 发送给对方"
echo "  2. 对方运行: tar -xzf ${PACKAGE_NAME}.tar.gz"
echo "  3. 对方运行: cd ${PACKAGE_NAME} && ./install.sh"
echo ""
echo "======================================"
