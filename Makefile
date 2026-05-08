.PHONY: help build start stop restart logs clean shell test

help:
	@echo "RPOW2 挖矿程序 - 可用命令:"
	@echo ""
	@echo "  make build      - 构建 Docker 镜像"
	@echo "  make start      - 启动挖矿程序"
	@echo "  make stop       - 停止挖矿程序"
	@echo "  make restart    - 重启挖矿程序"
	@echo "  make logs       - 查看实时日志"
	@echo "  make status     - 查看容器状态"
	@echo "  make clean      - 清理容器和镜像"
	@echo "  make shell      - 进入容器 Shell"
	@echo "  make test       - 本地测试运行（不使用 Docker）"
	@echo ""

build:
	@echo "📦 构建 Docker 镜像..."
	docker-compose build

start:
	@echo "🚀 启动挖矿程序..."
	docker-compose up -d
	@echo "✅ 挖矿程序已启动"
	@echo "查看日志: make logs"

stop:
	@echo "🛑 停止挖矿程序..."
	docker-compose down
	@echo "✅ 挖矿程序已停止"

restart:
	@echo "🔄 重启挖矿程序..."
	docker-compose restart
	@echo "✅ 挖矿程序已重启"

logs:
	docker-compose logs -f

status:
	docker-compose ps

clean:
	@echo "🧹 清理容器和镜像..."
	docker-compose down -v --rmi all
	@echo "✅ 清理完成"

shell:
	docker-compose exec rpow2-miner sh

test:
	@echo "🧪 本地测试运行..."
	@if [ -z "$(RPOW_SERVER_URL)" ]; then \
		echo "❌ 错误: 请先设置 RPOW_SERVER_URL 环境变量"; \
		exit 1; \
	fi
	node --experimental-strip-types miner.ts
