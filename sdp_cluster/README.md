# SDP Cluster Demo

This folder is a clean, self-contained local lab for an RTM-style Spark real-time pipeline.

What it brings up:

- Redpanda
- Postgres
- MinIO
- Iceberg REST
- Trino
- a standalone Spark master and workers
- one real-time pipeline runner that reads from Redpanda and keeps two Spark streaming queries alive:
  - `enriched_events`
  - `bucket_rollup`

The data-producing container writes the same event into:

- Kafka for the real-time Spark source
- Postgres for the bucket rules lookup table and raw inspection

The pipeline logic lives in a Python Spark streaming app under [`streaming-apps/`](./streaming-apps):

- [`streaming-apps/sdp_realtime_stream.py`](./streaming-apps/sdp_realtime_stream.py)

The runner submits a Spark application to the shared cluster, so updating logic means restarting only the pipeline runner, not the cluster. Because the source is Kafka, the Spark application should remain active instead of completing immediately.

## Start

```bash
make up
```

## Query the Iceberg outputs

```bash
make query-groupby
make query-narrow
```

## Restart only the pipeline runner

```bash
make restart-pipeline
```

## Update stream definitions without restarting the cluster

```bash
make update-streams
```

## Stop everything

```bash
make down
```
