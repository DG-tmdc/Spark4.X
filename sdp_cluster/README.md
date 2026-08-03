# SDP Cluster Demo

This folder is a clean, self-contained local lab for an SDP-style Spark real-time pipeline.

What it brings up:

- Redpanda
- Redpanda Console
- Postgres
- MinIO
- Iceberg REST
- Trino
- a standalone Spark master and workers
- one declarative pipeline runner that reads from Redpanda and keeps two Spark streaming tables alive:
  - `enriched_events`
  - `bucket_rollup`

The data-producing container writes the same event into:

- Kafka for the real-time Spark source
- Postgres for the bucket rules lookup table and raw inspection

The pipeline logic now follows Spark Declarative Pipelines:

- [`transformations/raw_events.py`](./transformations/raw_events.py)
- [`pipelines/pipeline.sql`](./pipelines/pipeline.sql)

The runner submits a Spark Declarative Pipelines job to the shared cluster, so updating logic means restarting only the pipeline runner, not the cluster. Because the source is Kafka, the Spark application should remain active instead of completing immediately.

## Start

```bash
make up
```

Open Redpanda Console at [http://localhost:8084](http://localhost:8084).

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
