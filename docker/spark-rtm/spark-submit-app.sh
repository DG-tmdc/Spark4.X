#!/usr/bin/env sh
set -eu

MASTER_URL="${SPARK_MASTER_URL:-spark://spark-master:7077}"
APP_DIR="${SPARK_APP_DIR:-/opt/app}"
APP_FILE="${SPARK_APP_FILE:-rtm_kafka_app.py}"
UI_PORT="${SPARK_UI_PORT:-4040}"
PACKAGES="${SPARK_PACKAGES:-org.apache.spark:spark-sql-kafka-0-10_2.13:4.1.2}"
PLUGINS="${SPARK_PLUGINS:-}"
CORES_MAX="${SPARK_CORES_MAX:-}"
EXECUTOR_MEMORY="${SPARK_EXECUTOR_MEMORY:-}"

until curl -fsS "http://spark-master:8080" >/dev/null; do
  sleep 2
done

set -- \
  /opt/spark/bin/spark-submit \
  --master "$MASTER_URL" \
  --deploy-mode client \
  --conf "spark.ui.port=$UI_PORT" \
  --conf "spark.ui.host=0.0.0.0" \
  --conf "spark.driver.bindAddress=0.0.0.0" \
  --conf "spark.sql.shuffle.partitions=2"

if [ -n "$PLUGINS" ]; then
  set -- "$@" --conf "spark.plugins=$PLUGINS"
fi

if [ -n "$CORES_MAX" ]; then
  set -- "$@" --conf "spark.cores.max=$CORES_MAX"
fi

if [ -n "$EXECUTOR_MEMORY" ]; then
  set -- "$@" --conf "spark.executor.memory=$EXECUTOR_MEMORY"
fi

set -- "$@" \
  --packages "$PACKAGES" \
  "$APP_DIR/$APP_FILE"

exec "$@"
