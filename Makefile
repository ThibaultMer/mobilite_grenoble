.PHONY: help setup docker-up docker-down docker-logs \
		 install-deps kafka db-init \
         test clean

LOAD_ENV = set -a; . ./.env; set +a;

help:
	@echo "Mobilité Grenoble — Available targets:"
	@echo "  setup              — Install dependencies and setup environment"
	@echo "  docker-up          — Start Docker services (Kafka, PostgreSQL)"
	@echo "  docker-down        — Stop Docker services"
	@echo "  docker-logs        — Show Docker logs"
	@echo "  db-init            — Initialize PostgreSQL schema"
	@echo "  kafka              — Create Kafka topics"
	@echo "  test               — Run tests"
	@echo "  clean              — Clean up (logs, checkpoints, __pycache__)"

setup: install-deps docker-up db-init kafka
	@echo "✅ Setup complete!"

install-deps:
	@echo "📦 Installing Python dependencies..."
	pip install --upgrade pip
	pip install -r requirements.txt

docker-up:
	@echo "🚀 Starting Docker services..."
	docker compose up -d --wait
	@echo "✅ Services running!"

docker-down:
	@echo "🛑 Stopping Docker services..."
	docker compose down

docker-logs:
	docker compose logs -f

db-init:
	@echo "🗄️  Initializing PostgreSQL..."
	$(LOAD_ENV) docker compose exec postgres psql -U "$$POSTGRES_USER" -d "$$POSTGRES_DB" -f /docker-entrypoint-initdb.d/01_raw_layer.sql

kafka:
	@echo "📝 Creating Kafka topics..."
	$(LOAD_ENV) docker compose exec kafka kafka-topics --create \
		--bootstrap-server "$$KAFKA_BOOTSTRAP" \
		--topic "$$KAFKA_STATIC_TOPIC" \
		--partitions 1 \
		--replication-factor 1 \
		--if-not-exists
	$(LOAD_ENV) docker compose exec kafka kafka-topics --create \
		--bootstrap-server "$$KAFKA_BOOTSTRAP" \
		--topic "$$KAFKA_RT_TOPIC" \
		--partitions 3 \
		--replication-factor 1 \
		--if-not-exists
	@echo "✅ Topics created"

test:
	@echo "🧪 Running tests..."
	$(LOAD_ENV) \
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
