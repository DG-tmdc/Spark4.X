.PHONY: help lakehouse-up lakehouse-seed lakehouse-query lakehouse-down rtm-up rtm-query rtm-down sdp-cluster-up sdp-cluster-query-groupby sdp-cluster-query-narrow sdp-cluster-restart-groupby sdp-cluster-restart-narrow sdp-cluster-update-streams sdp-cluster-down sdp-cluster-download-jars

help: ## Show available commands
	@echo 'Usage: make [target]'
	@echo ''
	@grep -E '^[a-zA-Z_-]+:.*?## .*$$' $(MAKEFILE_LIST) | awk 'BEGIN {FS = ":.*?## "}; {printf "  %-18s %s\n", $$1, $$2}'

lakehouse-up: ## Start MinIO, Iceberg REST, and Trino
	./scripts/lakehouse-up.sh

lakehouse-seed: ## Seed the CloudEvents-style Iceberg table
	./scripts/lakehouse-seed.sh

lakehouse-query: ## Query the seeded CloudEvents-style table
	./scripts/lakehouse-query.sh

lakehouse-down: ## Stop the Docker stack and remove volumes
	./scripts/lakehouse-down.sh

rtm-up: ## Start the Dockerized continuous streaming demo
	./scripts/rtm-up.sh

rtm-query: ## Consume a few records from the RTM output topic
	./scripts/rtm-query.sh

rtm-down: ## Stop the RTM Docker stack and remove volumes
	./scripts/rtm-down.sh

sdp-cluster-up: ## Start the clean cluster-based SDP lab
	$(MAKE) -C sdp_cluster up

sdp-cluster-download-jars: ## Download the Iceberg/Postgres jars once into repo-root deps/
	./scripts/download-sdp-jars.sh

sdp-cluster-query-groupby: ## Query the groupby Iceberg output
	$(MAKE) -C sdp_cluster query-groupby

sdp-cluster-query-narrow: ## Query the narrow Iceberg output
	$(MAKE) -C sdp_cluster query-narrow

sdp-cluster-restart-groupby: ## Restart the combined pipeline runner
	$(MAKE) -C sdp_cluster update-streams

sdp-cluster-restart-narrow: ## Restart the combined pipeline runner
	$(MAKE) -C sdp_cluster update-streams

sdp-cluster-update-streams: ## Update the pipeline definitions without restarting the cluster
	$(MAKE) -C sdp_cluster update-streams

sdp-cluster-down: ## Stop the clean SDP lab and remove volumes
	$(MAKE) -C sdp_cluster down
