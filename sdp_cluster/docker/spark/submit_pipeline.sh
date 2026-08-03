#!/usr/bin/env sh
set -eu

MASTER_URL="${SPARK_MASTER_URL:-spark://spark-master:7077}"
APP_NAME="${APP_NAME:-sdp-pipeline}"
SQL_FILE="${SQL_FILE:-/workspace/pipelines/groupby.sql}"
UI_PORT="${SPARK_UI_PORT:-4040}"
PACKAGES="${SPARK_PACKAGES:-org.apache.iceberg:iceberg-spark-runtime-4.1_2.13:1.11.0,org.apache.iceberg:iceberg-aws-bundle:1.11.0,org.postgresql:postgresql:42.7.4}"

exec /opt/spark/bin/spark-submit \
  --master "$MASTER_URL" \
  --deploy-mode client \
  --conf "spark.ui.port=$UI_PORT" \
  --conf "spark.ui.host=0.0.0.0" \
  --conf "spark.sql.shuffle.partitions=${SPARK_SHUFFLE_PARTITIONS:-4}" \
  --conf "spark.sql.defaultCatalog=iceberg" \
  --conf "spark.sql.extensions=org.apache.iceberg.spark.extensions.IcebergSparkSessionExtensions" \
  --conf "spark.sql.catalog.iceberg=org.apache.iceberg.spark.SparkCatalog" \
  --conf "spark.sql.catalog.iceberg.type=rest" \
  --conf "spark.sql.catalog.iceberg.uri=http://iceberg-rest:8181" \
  --conf "spark.sql.catalog.iceberg.warehouse=s3://warehouse/" \
  --conf "spark.sql.catalog.iceberg.io-impl=org.apache.iceberg.aws.s3.S3FileIO" \
  --conf "spark.sql.catalog.iceberg.s3.endpoint=http://minio:9000" \
  --conf "spark.sql.catalog.iceberg.s3.path-style-access=true" \
  --conf "spark.sql.catalog.iceberg.s3.access-key-id=admin" \
  --conf "spark.sql.catalog.iceberg.s3.secret-access-key=password" \
  --conf "spark.sql.catalog.iceberg.s3.region=us-east-1" \
  --conf "spark.sql.catalog.postgres=org.apache.spark.sql.execution.datasources.v2.jdbc.JDBCTableCatalog" \
  --conf "spark.sql.catalog.postgres.url=jdbc:postgresql://postgres:5432/sdp" \
  --conf "spark.sql.catalog.postgres.driver=org.postgresql.Driver" \
  --conf "spark.sql.catalog.postgres.user=sdp" \
  --conf "spark.sql.catalog.postgres.password=sdp" \
  --conf "spark.sql.catalog.postgres.pushDownPredicate=true" \
  --conf "spark.sql.catalog.postgres.pushDownAggregate=true" \
  --conf "spark.sql.catalog.postgres.pushDownLimit=true" \
  --conf "spark.executor.memory=${SPARK_EXECUTOR_MEMORY:-512m}" \
  --packages "$PACKAGES" \
  /workspace/run_sql_pipeline.py \
  --sql-file "$SQL_FILE" \
  --app-name "$APP_NAME"
