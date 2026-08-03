.PHONY: infra-up processing-time available-now continuous-iceberg rtm-iceberg update-mode rtm-kafka sdp-bounded checkpoint-restart complete-mode ps logs stop

COMPOSE := docker compose -f docker-compose.yml
RUNNER := /bin/sh /repo/iceberg/common/run_spark_claim.sh
CLAIM ?= 01_processing_time_iceberg_supported
DRIVER_NAME ?= iceberg-claim-driver

infra-up: ## Start the shared Redpanda, Iceberg, and Spark infrastructure
	$(MAKE) -C ../sdp_cluster download-jars
	$(MAKE) -C ../sdp_cluster infra-up
	docker compose -f ../sdp_cluster/docker-compose.yml up -d iceberg-init
	$(COMPOSE) build claim-runner

define run-claim
	$(COMPOSE) run -d --name $(DRIVER_NAME) --no-deps \
		-e SPARK_DRIVER_HOST=$(DRIVER_NAME) \
		-e CLAIM_APP=/repo/iceberg/$(1)/app.py \
		claim-runner $(RUNNER)
endef

processing-time: ## Positive: always-running micro-batch -> Iceberg
	$(call run-claim,01_processing_time_iceberg_supported)

available-now: ## Positive: bounded AvailableNow -> Iceberg
	$(call run-claim,02_available_now_iceberg_supported)

continuous-iceberg: ## Negative: legacy Continuous -> Iceberg
	$(call run-claim,03_continuous_iceberg_unsupported)

rtm-iceberg: ## Negative: Spark 4.1 RTM -> Iceberg
	$(call run-claim,04_rtm_iceberg_unsupported)

update-mode: ## Negative: update output mode -> Iceberg
	$(call run-claim,05_update_mode_iceberg_unsupported)

rtm-kafka: ## Positive: Spark 4.1 RTM -> Redpanda
	$(call run-claim,06_rtm_kafka_supported)

sdp-bounded: ## Positive: SDP AvailableNow update writes and exits
	$(COMPOSE) run -d --name $(DRIVER_NAME) --no-deps \
		-e SPARK_DRIVER_HOST=$(DRIVER_NAME) \
		claim-runner /bin/sh /repo/iceberg/common/run_sdp_claim.sh

checkpoint-restart: ## Positive: restart from the same Kafka checkpoint
	$(call run-claim,08_checkpoint_restart_incremental)

complete-mode: ## Positive: complete-mode aggregation -> Iceberg
	$(call run-claim,09_complete_mode_iceberg_supported)

ps:
	docker ps -a --filter name=iceberg-claim --format 'table {{.Names}}\t{{.Status}}\t{{.Image}}'

logs:
	docker logs -f $(DRIVER_NAME)

stop:
	docker rm -f $(DRIVER_NAME)
