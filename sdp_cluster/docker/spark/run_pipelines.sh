#!/usr/bin/env sh
set -eu

SPEC="${1:?spec path required}"
UI_PORT="${SPARK_UI_PORT:-4040}"
AWS_REGION="${AWS_REGION:-us-east-1}"
JARS_DIR="${SPARK_JARS_DIR:-/deps}"
JARS="${SPARK_JARS:-${JARS_DIR}/iceberg-spark-runtime-4.1_2.13-1.11.0.jar,${JARS_DIR}/iceberg-aws-bundle-1.11.0.jar,${JARS_DIR}/postgresql-42.7.4.jar}"
PACKAGES="${SPARK_PACKAGES:-org.apache.spark:spark-sql-kafka-0-10_2.13:4.1.2}"

exec spark-pipelines run \
  --conf "spark.jars=$JARS" \
  --conf "spark.ui.port=$UI_PORT" \
  --conf "spark.ui.host=0.0.0.0" \
  --packages "$PACKAGES" \
  --conf "spark.driverEnv.AWS_REGION=$AWS_REGION" \
  --conf "spark.driverEnv.AWS_DEFAULT_REGION=$AWS_REGION" \
  --conf "spark.executorEnv.AWS_REGION=$AWS_REGION" \
  --conf "spark.executorEnv.AWS_DEFAULT_REGION=$AWS_REGION" \
  --spec "$SPEC"
