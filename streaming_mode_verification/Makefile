.PHONY: microbatch-up continuous-iceberg rtm-iceberg rtm-kafka ps logs stop

ROOT := $(abspath ..)
COMPOSE := docker compose -f $(ROOT)/sdp_cluster/docker-compose.yml
REPO_MOUNT := -v "$(ROOT):/repo:ro"
CHECKPOINT_MOUNT := -v "$(ROOT)/streaming_mode_verification/checkpoints:/checkpoints:rw"
RUNNER := /bin/sh /repo/streaming_mode_verification/run_verification.sh
DRIVER_NAME ?= sdp-verify-driver

define run-detached
	$(COMPOSE) run -d --name $(DRIVER_NAME) --no-deps \
		$(REPO_MOUNT) $(CHECKPOINT_MOUNT) \
		-e SPARK_DRIVER_HOST=$(DRIVER_NAME) \
		-e VERIFY_MODE=$(1) -e VERIFY_SINK=$(2) \
		sdp-pipeline $(RUNNER)
endef

microbatch-up: ## Run persistent processing-time Pipe SQL -> Iceberg
	$(call run-detached,microbatch,iceberg)

continuous-iceberg: ## Verify legacy Continuous Processing rejects Pipe SQL
	$(call run-detached,continuous,iceberg)

rtm-iceberg: ## Verify Spark 4.1 RTM rejects Iceberg
	$(call run-detached,rtm,iceberg)

rtm-kafka: ## Run persistent Spark 4.1 RTM Pipe SQL -> Redpanda
	$(call run-detached,rtm,kafka)

ps: ## Show verification driver and Spark cluster status
	docker ps -a --filter name=sdp-verify --format 'table {{.Names}}\t{{.Status}}\t{{.Image}}'

logs: ## Follow the selected verification driver
	docker logs -f $(DRIVER_NAME)

stop: ## Stop and remove the selected verification driver
	docker rm -f $(DRIVER_NAME)
