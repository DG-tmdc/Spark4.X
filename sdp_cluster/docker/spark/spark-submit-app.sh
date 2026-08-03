#!/usr/bin/env sh
set -eu

MASTER_URL="${SPARK_MASTER_URL:-spark://spark-master:7077}"
APP_DIR="${SPARK_APP_DIR:-/workspace/streaming-apps}"
APP_FILE="${SPARK_APP_FILE:-sdp_realtime_stream.py}"
UI_PORT="${SPARK_UI_PORT:-4040}"
AWS_REGION="${AWS_REGION:-us-east-1}"
JARS_DIR="${SPARK_JARS_DIR:-/deps}"
JARS="${SPARK_JARS:-${JARS_DIR}/iceberg-spark-runtime-4.1_2.13-1.11.0.jar,${JARS_DIR}/iceberg-aws-bundle-1.11.0.jar,${JARS_DIR}/postgresql-42.7.4.jar}"
PACKAGES="${SPARK_PACKAGES:-org.apache.spark:spark-sql-kafka-0-10_2.13:4.1.2}"

until curl -fsS "http://spark-master:8081" >/dev/null; do
  sleep 2
done

exec /opt/spark/bin/spark-submit \
  --master "$MASTER_URL" \
  --deploy-mode client \
  --conf "spark.ui.port=$UI_PORT" \
  --conf "spark.ui.host=0.0.0.0" \
  --conf "spark.driver.bindAddress=0.0.0.0" \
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
  --conf "spark.driverEnv.AWS_REGION=$AWS_REGION" \
  --conf "spark.driverEnv.AWS_DEFAULT_REGION=$AWS_REGION" \
  --conf "spark.executorEnv.AWS_REGION=$AWS_REGION" \
  --conf "spark.executorEnv.AWS_DEFAULT_REGION=$AWS_REGION" \
  --conf "spark.jars=$JARS" \
  --packages "$PACKAGES" \
  "$APP_DIR/$APP_FILE"
