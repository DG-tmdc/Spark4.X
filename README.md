# Spark 4.1.x + Iceberg Variant POC

This repo is a minimal shell-first proof of concept for:

- Apache Spark 4.1.x
- Apache Iceberg 1.11.0
- Spark `variant` values
- Writing those values into an Iceberg table

It also includes a Dockerized lakehouse stack modeled after your Spark example:

- MinIO object storage
- Iceberg REST catalog using the Apache `iceberg-rest-fixture:latest` image
- Trino 482, which supports the Iceberg `VARIANT` type

## What this demo does

The demo:

1. Starts Spark with the Iceberg Spark 4.1 runtime.
2. Creates a local Iceberg catalog backed by `./warehouse`.
3. Creates a table with a `variant` column.
4. Inserts a few rows using `parse_json(...)`.
5. Reads the data back and uses `variant` functions like `try_variant_get` and `schema_of_variant`.

## Requirements

- Java 17+
- Spark 4.1.x distribution available locally, or use the bootstrap script below
- `spark-sql` or `spark-shell`

## Download Spark 4.1.2

If you do not already have Spark installed, the easiest shell-first setup is to keep it under your home directory:

```bash
export SPARK_VERSION=4.1.2
export SPARK_HOME="$HOME/.spark/spark-$SPARK_VERSION"
mkdir -p "$HOME/.spark"
curl -fL "https://archive.apache.org/dist/spark/spark-$SPARK_VERSION/spark-$SPARK_VERSION-bin-hadoop3.tgz" -o /tmp/spark.tgz
tar -xzf /tmp/spark.tgz -C "$HOME/.spark"
mv "$HOME/.spark/spark-$SPARK_VERSION-bin-hadoop3" "$SPARK_HOME"
export PATH="$SPARK_HOME/bin:$PATH"
spark-sql --version
```

Then add the two environment variables to your shell profile:

```bash
export SPARK_HOME="$HOME/.spark/spark-4.1.2"
export PATH="$SPARK_HOME/bin:$PATH"
```

## Run It

To connect Spark SQL CLI to the Dockerized Iceberg REST catalog:

```bash
spark-sql \
  --packages org.apache.iceberg:iceberg-spark-runtime-4.1_2.13:1.11.0,org.apache.iceberg:iceberg-aws-bundle:1.11.0,io.dataflint:dataflint-spark4_2.13:0.9.9 \
  --conf spark.plugins=io.dataflint.spark.SparkDataflintPlugin \
  --conf spark.sql.extensions=org.apache.iceberg.spark.extensions.IcebergSparkSessionExtensions \
  --conf spark.sql.defaultCatalog=iceberg \
  --conf spark.sql.catalog.iceberg=org.apache.iceberg.spark.SparkCatalog \
  --conf spark.sql.catalog.iceberg.type=rest \
  --conf spark.sql.catalog.iceberg.uri=http://localhost:8181 \
  --conf spark.sql.catalog.iceberg.warehouse=s3://warehouse/ \
  --conf spark.sql.catalog.iceberg.io-impl=org.apache.iceberg.aws.s3.S3FileIO \
  --conf spark.sql.catalog.iceberg.s3.endpoint=http://localhost:9000 \
  --conf spark.sql.catalog.iceberg.s3.path-style-access=true \
  --conf spark.sql.catalog.iceberg.s3.access-key-id=admin \
  --conf spark.sql.catalog.iceberg.s3.secret-access-key=password \
  --conf spark.sql.catalog.iceberg.s3.region=us-east-1
```

If you want to run the local SQL-only POC instead, use:

```bash
spark-sql \
  --packages org.apache.iceberg:iceberg-spark-runtime-4.1_2.13:1.11.0,org.apache.iceberg:iceberg-aws-bundle:1.11.0,io.dataflint:dataflint-spark4_2.13:0.9.9 \
  --conf spark.plugins=io.dataflint.spark.SparkDataflintPlugin \
  --conf spark.sql.extensions=org.apache.iceberg.spark.extensions.IcebergSparkSessionExtensions \
  --conf spark.sql.catalog.spark_catalog=org.apache.iceberg.spark.SparkSessionCatalog \
  --conf spark.sql.catalog.spark_catalog.type=hive \
  --conf spark.sql.catalog.local=org.apache.iceberg.spark.SparkCatalog \
  --conf spark.sql.catalog.local.type=hadoop \
  --conf spark.sql.catalog.local.warehouse=$PWD/warehouse \
  -f sql/variant_iceberg_poc.sql
```

## Docker Stack

The Docker stack mirrors the structure of the example under
`/Users/divyamgarg/Documents/work/newPull/vulcan/examples/spark`:

- `minio` provides the warehouse bucket
- `iceberg-rest` is the catalog service
- `trino` queries the Iceberg table and reads `VARIANT` columns

Start it with:

```bash
make lakehouse-up
```

Seed the CloudEvents-style table:

```bash
make lakehouse-seed
```

Query it back:

```bash
make lakehouse-query
```

## Notes

- Spark 4.1.2 docs include `parse_json`, `variant_get`, `try_variant_get`, `variant_explode`, and related functions.
- Iceberg 1.11.0 Spark docs map Iceberg `variant` to Spark `variant` for Spark 4.0+.
- If your Spark distribution uses a different Scala binary version, change `2.13` in the package coordinate to match your Spark build.
- The Docker stack uses `apache/iceberg-rest-fixture:latest` so you do not need to pin a tag during the POC.
- The `VARIANT` table itself is still created with `format_version = 3`, which is what Trino needs for `VARIANT` support.
- Trino 482 docs say `format_version = 3` is required for tables containing `VARIANT` columns.
- If Spark rejects `CAST(JSON '...' AS VARIANT)`, use `parse_json('...')` directly.
- Dataflint is added as a Spark plugin via `spark.plugins=io.dataflint.spark.SparkDataflintPlugin`.

## Files

- `sql/variant_iceberg_poc.sql`: the runnable demo script
- `scripts/run_variant_poc.sh`: a convenience wrapper for the command above
- `sql/cloudevents_variant_init.sql`: CloudEvents-style seed table for Trino + Iceberg REST
- `sql/cloudevents_variant_query.sql`: query that reads `VARIANT` header and data fields
- `sql/variant_bulk_seed.sql`: larger Spark SQL bulk seed for `users` and `events`
- `scripts/lakehouse-up.sh`: starts MinIO, Iceberg REST, and Trino
- `scripts/lakehouse-seed.sh`: seeds the CloudEvents table via Trino CLI
- `scripts/lakehouse-query.sh`: queries the seeded table via Trino CLI

## RTM Docker Demo

This repo also includes a Dockerized Spark 4.1 standalone cluster demo that:

- starts Redpanda as a local Kafka-compatible broker
- starts Postgres as a mirrored source of truth for the same events
- starts a Spark master plus two Spark worker containers
- runs separate Spark driver containers for the `groupBy` and narrow-transform examples
- continuously produces JSON events into an input topic
- also writes the same events into Postgres for declarative SQL pipelines
- writes processed data to output topics you can consume separately
- exposes the Spark UIs on `http://localhost:4040`, `http://localhost:4041`, and the master UI on `http://localhost:8080`

Start it with:

```bash
./scripts/rtm-up.sh
```

Read processed output with:

```bash
./scripts/rtm-query.sh
```

## SDP Real-Time Pipeline

The real-time SDP pipeline now lives in:

- `sdp_cluster/streaming-apps/sdp_realtime_stream.py`
- `sdp_cluster/docker/spark/spark-submit-app.sh`

It reads JSON events from Redpanda, enriches them with Postgres bucket metadata, and writes the live results into the Iceberg REST catalog backed by MinIO.

Run it with:

```bash
make sdp-cluster-up
```

Query the Iceberg sinks with:

```bash
make sdp-cluster-query-groupby
make sdp-cluster-query-narrow
```

Stop it with:

```bash
make sdp-cluster-down
```

## Clean Cluster Lab

If you want a fresh, isolated cluster-based demo with its own Docker Compose file and restartable pipeline runners, use:

- `sdp_cluster/docker-compose.yml`
- `sdp_cluster/Makefile`

The root Makefile also forwards the main actions:

```bash
make sdp-cluster-up
make sdp-cluster-query-groupby
make sdp-cluster-query-narrow
make sdp-cluster-restart-groupby
make sdp-cluster-restart-narrow
make sdp-cluster-down
```

That stack keeps Redpanda, Postgres, MinIO, Iceberg REST, Trino, a Spark master, Spark workers, and two separate pipeline runners in one place.
