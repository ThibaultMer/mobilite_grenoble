.PHONY: help setup docker-up docker-down docker-logs \
         install-deps kafka-create-topics db-init \
         test clean

help:
	@echo "Mobilité Grenoble — Available targets:"
	@echo "  setup              — Install dependencies and setup environment"
	@echo "  docker-up          — Start Docker services (Kafka, PostgreSQL)"
	@echo "  docker-down        — Stop Docker services"
	@echo "  docker-logs        — Show Docker logs"
	@echo "  db-init            — Initialize PostgreSQL schema"
	@echo "  kafka-create-topics— Create Kafka topics"
	@echo "  test               — Run tests"
	@echo "  clean              — Clean up (logs, checkpoints, __pycache__)"

setup: install-deps docker-up db-init kafka-create-topics
	@echo "✅ Setup complete!"

install-deps:
	@echo "📦 Installing Python dependencies..."
	pip install --upgrade pip
	pip install -r requirements.txt

docker-up:
	@echo "🚀 Starting Docker services..."
	docker-compose up -d
	@echo "⏳ Waiting for services to be ready..."
	sleep 10
	@echo "✅ Services running! Check status with: make docker-logs"

docker-down:
	@echo "🛑 Stopping Docker services..."
	docker-compose down

docker-logs:
	docker-compose logs -f

db-init:
	@echo "🗄️  Initializing PostgreSQL..."
	docker-compose exec postgres psql -U mobilite_user -d mobilite_grenoble -f /docker-entrypoint-initdb.d/01_raw_layer.sql

kafka-create-topics:
	@echo "📝 Creating Kafka topics..."
	docker-compose exec kafka kafka-topics --create \
		--bootstrap-server localhost:9092 \
		--topic gtfs-static \
		--partitions 1 \
		--replication-factor 1 \
		--if-not-exists
	docker-compose exec kafka kafka-topics --create \
		--bootstrap-server localhost:9092 \
		--topic rt-updates \
		--partitions 3 \
		--replication-factor 1 \
		--if-not-exists
	@echo "✅ Topics created"

test:
	@echo "🧪 Running tests..."
	pytest tests/ -v --cov=src

clean:
	@echo "🧹 Cleaning up..."
	find . -type d -name __pycache__ -exec rm -rf {} + 2>/dev/null || true
	find . -type f -name "*.pyc" -delete
	rm -rf .pytest_cache .coverage htmlcov
	rm -rf /tmp/spark_checkpoints
	rm -rf logs/*.log
	@echo "✅ Cleanup complete"

.DEFAULT_GOAL := help
