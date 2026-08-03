.PHONY: help up infra-up streams-up restart-streams update-streams download-jars query-groupby query-narrow ps down

ROOT := $(abspath ..)
COMPOSE := docker compose -f $(ROOT)/sdp_cluster/docker-compose.yml
REPO_MOUNT := -v "$(ROOT):/repo:ro"
PIPELINE_STORAGE_MOUNT := -v "$(ROOT)/sdp_pipe_sql/pipeline-storage:/repo/sdp_pipe_sql/pipeline-storage:rw"
PIPELINE_SCRIPT := /repo/sdp_cluster/docker/spark/run_pipelines.sh
PIPELINE_SPEC := /repo/sdp_pipe_sql/spark-pipeline.yml
PIPELINE_CMD := /bin/sh $(PIPELINE_SCRIPT) $(PIPELINE_SPEC)
PIPELINE_START_DELAY ?= 3

help: ## Show available commands
	@echo 'Usage: make [target]'
	@echo ''
	@grep -E '^[a-zA-Z_-]+:.*?## .*$$' $(MAKEFILE_LIST) | awk 'BEGIN {FS = ":.*?## "}; {printf "  %-22s %s\n", $$1, $$2}'

download-jars: ## Download the Iceberg/Postgres jars once into repo-root deps/
	../scripts/download-sdp-jars.sh

infra-up: ## Start only the shared infrastructure and Spark cluster
	$(MAKE) -C $(ROOT)/sdp_cluster infra-up

streams-up: ## Start the SQL-only SDP runner without touching the cluster
	sleep $(PIPELINE_START_DELAY)
	$(COMPOSE) run -d --build --no-deps $(REPO_MOUNT) $(PIPELINE_STORAGE_MOUNT) sdp-pipeline $(PIPELINE_CMD)

up: ## Start the full cluster and the SQL-only SDP pipeline
	$(MAKE) download-jars
	$(MAKE) infra-up
	$(MAKE) streams-up

restart-streams: ## Recreate only the SQL-only pipeline runner
	$(MAKE) streams-up

update-streams: ## Update the SQL pipeline without restarting the cluster
	$(MAKE) streams-up

query-groupby: ## Query the Iceberg rollup output
	$(MAKE) -C $(ROOT)/sdp_cluster query-groupby

query-narrow: ## Query the Iceberg enriched output
	$(MAKE) -C $(ROOT)/sdp_cluster query-narrow

ps: ## Show container status
	$(COMPOSE) ps

down: ## Stop the stack and remove volumes
	$(MAKE) -C $(ROOT)/sdp_cluster down
