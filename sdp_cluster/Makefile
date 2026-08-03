.PHONY: help up infra-up streams-up restart-pipeline restart-streams update-streams query-groupby query-narrow logs-pipeline down ps download-jars

COMPOSE := docker compose -f docker-compose.yml

help: ## Show available commands
	@echo 'Usage: make [target]'
	@echo ''
	@grep -E '^[a-zA-Z_-]+:.*?## .*$$' $(MAKEFILE_LIST) | awk 'BEGIN {FS = ":.*?## "}; {printf "  %-22s %s\n", $$1, $$2}'

up: ## Start the full cluster and the combined SDP pipeline
	$(COMPOSE) up -d --build redpanda redpanda-console postgres redpanda-init minio minio-init iceberg-rest trino iceberg-init spark-master spark-worker-1 spark-worker-2 producer sdp-pipeline

infra-up: ## Start only the shared infrastructure and Spark cluster
	$(COMPOSE) up -d --build redpanda redpanda-console postgres redpanda-init minio minio-init iceberg-rest trino iceberg-init spark-master spark-worker-1 spark-worker-2 producer

streams-up: ## Start the combined SDP runner without touching the cluster
	$(COMPOSE) up -d --build sdp-pipeline

download-jars: ## Download the Iceberg/Postgres jars once into repo-root deps/
	../scripts/download-sdp-jars.sh

restart-pipeline: ## Recreate only the combined pipeline runner
	$(COMPOSE) up -d --no-deps --build --force-recreate sdp-pipeline

restart-streams: ## Recreate the combined pipeline without recreating the cluster
	$(MAKE) restart-pipeline

update-streams: ## Update stream definitions and queries without restarting the cluster
	$(MAKE) restart-pipeline

query-groupby: ## Query the Iceberg rollup output
	docker run --rm --network sdp-cluster --entrypoint trino -v "$$(pwd)/sql:/sql" trinodb/trino:482 --server http://trino:8080 --catalog iceberg --schema sdp -f /sql/query_groupby.sql

query-narrow: ## Query the Iceberg enriched output
	docker run --rm --network sdp-cluster --entrypoint trino -v "$$(pwd)/sql:/sql" trinodb/trino:482 --server http://trino:8080 --catalog iceberg --schema sdp -f /sql/query_narrow.sql

logs-groupby: ## Follow the combined pipeline runner logs
	$(COMPOSE) logs -f sdp-pipeline

logs-pipeline: ## Follow the combined pipeline runner logs
	$(COMPOSE) logs -f sdp-pipeline

ps: ## Show container status
	$(COMPOSE) ps

down: ## Stop the stack and remove volumes
	$(COMPOSE) down -v
