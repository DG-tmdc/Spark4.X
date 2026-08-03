#!/usr/bin/env sh
set -eu

APP="${CLAIM_APP:?CLAIM_APP is required}"
MASTER_URL="${SPARK_MASTER_URL:-spark://spark-master:7077}"
DRIVER_HOST="${SPARK_DRIVER_HOST:-iceberg-claim-driver}"
JARS="/opt/spark/jars/spark-sql-kafka-0-10_2.13-4.1.2.jar,/opt/spark/jars/spark-token-provider-kafka-0-10_2.13-4.1.2.jar,/opt/spark/jars/kafka-clients-4.1.2.jar,/opt/spark/jars/commons-pool2-2.12.1.jar,/deps/iceberg-spark-runtime-4.1_2.13-1.11.0.jar,/deps/iceberg-aws-bundle-1.11.0.jar"
export PYTHONPATH="/repo/iceberg${PYTHONPATH:+:$PYTHONPATH}"
export AWS_REGION="${AWS_REGION:-us-east-1}"
export AWS_DEFAULT_REGION="${AWS_DEFAULT_REGION:-$AWS_REGION}"

exec /opt/spark/bin/spark-submit \
  --master "$MASTER_URL" \
  --deploy-mode client \
  --conf "spark.driver.host=$DRIVER_HOST" \
  --conf "spark.driver.bindAddress=0.0.0.0" \
  --conf "spark.sql.shuffle.partitions=4" \
  --conf "spark.sql.adaptive.enabled=false" \
  --conf "spark.sql.operatorPipeSyntaxEnabled=true" \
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
  --conf "spark.driverEnv.AWS_REGION=us-east-1" \
  --conf "spark.driverEnv.AWS_DEFAULT_REGION=us-east-1" \
  --conf "spark.executorEnv.AWS_REGION=us-east-1" \
  --conf "spark.executorEnv.AWS_DEFAULT_REGION=us-east-1" \
  --conf "spark.jars=$JARS" \
  "$APP"
