#!/usr/bin/env sh
set -eu

SPEC="/repo/iceberg/07_sdp_available_now_bounded/spark-pipeline.yml"
JARS="/opt/spark/jars/spark-sql-kafka-0-10_2.13-4.1.2.jar,/opt/spark/jars/spark-token-provider-kafka-0-10_2.13-4.1.2.jar,/opt/spark/jars/kafka-clients-4.1.2.jar,/opt/spark/jars/commons-pool2-2.12.1.jar,/deps/iceberg-spark-runtime-4.1_2.13-1.11.0.jar,/deps/iceberg-aws-bundle-1.11.0.jar"
export AWS_REGION="${AWS_REGION:-us-east-1}"
export AWS_DEFAULT_REGION="${AWS_DEFAULT_REGION:-$AWS_REGION}"

exec spark-pipelines run \
  --conf "spark.driver.bindAddress=0.0.0.0" \
  --conf "spark.jars=$JARS" \
  --spec "$SPEC"
