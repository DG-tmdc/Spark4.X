#!/usr/bin/env bash
set -euo pipefail

ROOT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
SPARK_HOME="${SPARK_HOME:-/Users/divyamgarg/Downloads/spark-4.1.2-bin-hadoop3}"
VENV="${VENV:-/private/tmp/sdp-venv}"

if [[ -f "$VENV/bin/activate" ]]; then
  # shellcheck disable=SC1090
  source "$VENV/bin/activate"
fi

export PATH="$SPARK_HOME/bin:$PATH"
export SPARK_LOCAL_IP="${SPARK_LOCAL_IP:-127.0.0.1}"
export SPARK_LOCAL_HOSTNAME="${SPARK_LOCAL_HOSTNAME:-localhost}"

spark-pipelines run \
  --spec "$ROOT_DIR/sdp_postgres_iceberg/spark-pipeline.yml" \
  --packages org.apache.iceberg:iceberg-spark-runtime-4.1_2.13:1.11.0,org.apache.iceberg:iceberg-aws-bundle:1.11.0,org.postgresql:postgresql:42.7.4,io.dataflint:dataflint-spark4_2.13:0.9.9 \
  --conf spark.plugins=io.dataflint.spark.SparkDataflintPlugin \
  --conf spark.sql.catalog.iceberg=org.apache.iceberg.spark.SparkCatalog \
  --conf spark.sql.catalog.iceberg.type=rest \
  --conf spark.sql.catalog.iceberg.uri=http://host.docker.internal:8181 \
  --conf spark.sql.catalog.iceberg.warehouse=s3://warehouse/ \
  --conf spark.sql.catalog.iceberg.io-impl=org.apache.iceberg.aws.s3.S3FileIO \
  --conf spark.sql.catalog.iceberg.s3.endpoint=http://host.docker.internal:9000 \
  --conf spark.sql.catalog.iceberg.s3.path-style-access=true \
  --conf spark.sql.catalog.iceberg.s3.access-key-id=admin \
  --conf spark.sql.catalog.iceberg.s3.secret-access-key=password \
  --conf spark.sql.catalog.iceberg.s3.region=us-east-1 \
  --conf spark.sql.catalog.postgres=org.apache.spark.sql.execution.datasources.v2.jdbc.JDBCTableCatalog \
  --conf spark.sql.catalog.postgres.url=jdbc:postgresql://host.docker.internal:5432/rtm \
  --conf spark.sql.catalog.postgres.driver=org.postgresql.Driver \
  --conf spark.sql.catalog.postgres.user=rtm \
  --conf spark.sql.catalog.postgres.password=rtm \
  --conf spark.sql.catalog.postgres.pushDownPredicate=true \
  --conf spark.sql.catalog.postgres.pushDownAggregate=true \
  --conf spark.sql.catalog.postgres.pushDownLimit=true
