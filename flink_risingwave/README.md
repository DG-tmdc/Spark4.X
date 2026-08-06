# Flink and RisingWave: Kafka to Iceberg

This lab compares two always-running streaming engines against the same source and destination infrastructure:

```text
sdp-input (Redpanda/Kafka)
  |-- Flink SQL ---------> iceberg.sdp.flink_events
  |                        `-> iceberg.sdp.flink_bucket_current
  `-- RisingWave SQL ----> iceberg.sdp.risingwave_events
                           `-> iceberg.sdp.risingwave_bucket_current
                              |
                         MinIO data files
                              |
                         Trino verification
```

The shared services come from `../sdp_cluster/docker-compose.yml`. This lab does not start Spark or submit an SDP pipeline.

## What each engine runs

### Flink

`flink/pipeline.sql` creates a Kafka source table, writes an append-only event history table, and also writes a bucket-keyed upsert table that behaves like a small SCD1 current-state layer. Flink owns Kafka offsets and operator state in checkpoints. A successful checkpoint makes the corresponding Iceberg files and snapshot visible.

This compact single-machine lab uses JobManager checkpoint storage because Docker local volumes are not a distributed filesystem. Production restart durability should use S3/HDFS checkpoint storage and Flink high availability; the five-second checkpoints here still exercise Kafka offset snapshots and atomic Iceberg commits while the cluster is running.

The history table demonstrates a real transformation: `bucket_label`, upper-cased `transformed_message`, and `message_length` are derived from every source event. The upsert table keeps the latest row per bucket so you can see keys being updated instead of only appended.

### RisingWave

`risingwave/pipeline.sql` creates a live Kafka source, an incrementally maintained history view, and a bucket-keyed current-state view that is sunk to Iceberg with upsert semantics. RisingWave persists its streaming graph and offsets in its own state volume; the SQL submission exits while the graph continues running.

The materialized views are RisingWave's internal continuously maintained relations. They are not the Iceberg destinations and do not require manual refreshes.

## Run both

From this folder:

```bash
make infra-up
make flink-up
make flink-submit
make risingwave-up
make risingwave-submit
```

Or start the infrastructure and both engines first:

```bash
make up
make flink-submit
make risingwave-submit
```

The first RisingWave start downloads a large multi-architecture image. Later starts reuse Docker's local image cache. Flink connector and Hadoop client bundle jars are cached in `deps/`; `make download-flink-jars` skips files that already exist. Iceberg's Flink catalog factory references Hadoop's configuration API even when the actual object-store implementation is `S3FileIO`.

## Prove that streaming continues

Run these twice, about 15 seconds apart:

```bash
make offsets
make status
make query
sleep 15
make offsets
make query
```

Expected result:

- `make flink-jobs` reports one `RUNNING` job.
- `make risingwave-status` reports one source, two materialized views, and two sinks.
- Both history row counts and current-state bucket values increase without rerunning either submit command.
- Flink UI: <http://localhost:8085>
- RisingWave UI: <http://localhost:5691>
- Redpanda Console: <http://localhost:8084>
- MinIO Console: <http://localhost:9001>

## Useful commands

```bash
make help
make flink-jobs
make risingwave-status
make query-flink
make query-risingwave
make logs-flink
make logs-risingwave
make flink-cancel
make down
```

`make down` stops only Flink and RisingWave and preserves RisingWave's state volume. `make clean` also deletes that local engine state. Neither command deletes the shared Iceberg warehouse.

## Delivery semantics

- Flink commits Iceberg data only after successful checkpoints; the interval here is five seconds.
- RisingWave uses an append-only Iceberg sink for the event history and an upsert Iceberg sink for the current-state table.
- `commit_checkpoint_interval = 1` is intentionally aggressive for a visible demo and creates many small Iceberg files; use a larger interval plus compaction in a real deployment.
- Iceberg remains snapshot-based, so rows appear to Trino in small atomic commits rather than one object-store write per Kafka event.
- Recreating an engine from empty state while retaining its destination table can replay source history. Use persisted state for restarts, or use new table/consumer identities for a clean replay experiment.
