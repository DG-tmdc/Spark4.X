.PHONY: help infra-up download-flink-jars up flink-up flink-submit flink-jobs flink-cancel risingwave-up risingwave-submit risingwave-status status query query-flink query-risingwave offsets logs-flink logs-risingwave down clean

COMPOSE := docker compose -f docker-compose.yml
SHARED_COMPOSE := docker compose -f ../sdp_cluster/docker-compose.yml
TRINO := docker exec sdp-trino trino --server http://localhost:8080 --catalog iceberg --schema sdp

help: ## Show available commands
	@echo 'Usage: make [target]'
	@echo ''
	@grep -E '^[a-zA-Z_-]+:.*?## .*$$' $(MAKEFILE_LIST) | awk 'BEGIN {FS = ":.*?## "}; {printf "  %-22s %s\n", $$1, $$2}'

infra-up: ## Start the common Kafka, producer, Iceberg, MinIO, and Trino services
	$(SHARED_COMPOSE) up -d redpanda redpanda-init redpanda-console postgres minio minio-init iceberg-rest trino iceberg-init producer

download-flink-jars: ## Download Flink Kafka and Iceberg connector jars once
	./scripts/download-flink-jars.sh

up: infra-up download-flink-jars flink-up risingwave-up ## Start both streaming engines (jobs are submitted separately)

flink-up: download-flink-jars ## Start the Flink JobManager and TaskManager
	$(COMPOSE) up -d flink-jobmanager flink-taskmanager

flink-submit: ## Submit the continuous Flink SQL Kafka-to-Iceberg job
	$(COMPOSE) run --rm --no-deps flink-sql-client

flink-jobs: ## Show Flink jobs and their runtime states
	@docker exec stream-flink-jobmanager wget -qO- http://localhost:8081/jobs/overview | jq .

flink-cancel: ## Cancel all currently running Flink jobs
	@./scripts/cancel-flink-jobs.sh

risingwave-up: ## Start persistent single-node RisingWave
	$(COMPOSE) up -d risingwave

risingwave-submit: ## Register the RisingWave Kafka source, transformation, and Iceberg sink
	./scripts/submit-risingwave.sh

risingwave-status: ## Show RisingWave streaming sources, materialized views, and sinks
	./scripts/risingwave-status.sh

status: ## Show containers and both engines' streaming objects
	$(COMPOSE) ps
	@$(MAKE) --no-print-directory flink-jobs || true
	@$(MAKE) --no-print-directory risingwave-status || true

query: query-flink query-risingwave ## Query both history and current-state Iceberg tables

query-flink: ## Query the Flink history and current-state tables through Trino
	$(TRINO) --execute "SELECT count(*) AS rows, min(event_id) AS first_id, max(event_id) AS last_id FROM flink_events; SELECT * FROM flink_events ORDER BY event_id DESC LIMIT 10; SELECT count(*) AS buckets, min(latest_event_id) AS first_latest_id, max(latest_event_id) AS last_latest_id FROM flink_bucket_current; SELECT * FROM flink_bucket_current ORDER BY bucket_id"

query-risingwave: ## Query the RisingWave history and current-state tables through Trino
	$(TRINO) --execute "SELECT count(*) AS rows, min(event_id) AS first_id, max(event_id) AS last_id FROM risingwave_events; SELECT * FROM risingwave_events ORDER BY event_id DESC LIMIT 10; SELECT count(*) AS buckets, min(latest_event_id) AS first_latest_id, max(latest_event_id) AS last_latest_id FROM risingwave_bucket_current; SELECT * FROM risingwave_bucket_current ORDER BY bucket_id"

offsets: ## Show the current Redpanda topic offsets
	docker exec sdp-redpanda rpk topic describe sdp-input -p

logs-flink: ## Follow Flink JobManager logs
	$(COMPOSE) logs -f flink-jobmanager

logs-risingwave: ## Follow RisingWave logs
	$(COMPOSE) logs -f risingwave

down: ## Stop only Flink and RisingWave; keep shared infrastructure and Iceberg data
	$(COMPOSE) down

clean: ## Stop engines and delete their local state volumes
	$(COMPOSE) down -v
