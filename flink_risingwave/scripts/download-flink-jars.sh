#!/bin/sh
set -eu

SCRIPT_DIR=$(CDPATH= cd -- "$(dirname -- "$0")" && pwd)
DEPS_DIR="$SCRIPT_DIR/../deps"
MAVEN_BASE="https://repo1.maven.org/maven2"

mkdir -p "$DEPS_DIR"

download() {
  url=$1
  output=$2

  if [ -s "$output" ]; then
    echo "Using cached $(basename "$output")"
    return
  fi

  echo "Downloading $(basename "$output")"
  curl -fL --retry 3 --retry-delay 2 "$url" -o "$output"
}

download \
  "$MAVEN_BASE/org/apache/flink/flink-sql-connector-kafka/5.0.0-2.1/flink-sql-connector-kafka-5.0.0-2.1.jar" \
  "$DEPS_DIR/flink-sql-connector-kafka-5.0.0-2.1.jar"
download \
  "$MAVEN_BASE/org/apache/iceberg/iceberg-flink-runtime-2.1/1.11.0/iceberg-flink-runtime-2.1-1.11.0.jar" \
  "$DEPS_DIR/iceberg-flink-runtime-2.1-1.11.0.jar"
download \
  "$MAVEN_BASE/org/apache/iceberg/iceberg-aws-bundle/1.11.0/iceberg-aws-bundle-1.11.0.jar" \
  "$DEPS_DIR/iceberg-aws-bundle-1.11.0.jar"
download \
  "$MAVEN_BASE/org/apache/hadoop/hadoop-client-api/3.4.1/hadoop-client-api-3.4.1.jar" \
  "$DEPS_DIR/hadoop-client-api-3.4.1.jar"
download \
  "$MAVEN_BASE/org/apache/hadoop/hadoop-client-runtime/3.4.1/hadoop-client-runtime-3.4.1.jar" \
  "$DEPS_DIR/hadoop-client-runtime-3.4.1.jar"

echo "Flink connector jars are ready in $DEPS_DIR"
