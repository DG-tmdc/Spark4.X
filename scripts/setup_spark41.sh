#!/usr/bin/env bash
set -euo pipefail

SPARK_VERSION="${SPARK_VERSION:-4.1.2}"
SPARK_HOME="${SPARK_HOME:-$HOME/.spark/spark-$SPARK_VERSION}"
SPARK_PARENT_DIR="$(dirname "$SPARK_HOME")"
SPARK_TGZ="/tmp/spark-${SPARK_VERSION}.tgz"
SPARK_URL="https://archive.apache.org/dist/spark/spark-${SPARK_VERSION}/spark-${SPARK_VERSION}-bin-hadoop3.tgz"

mkdir -p "$SPARK_PARENT_DIR"

if [[ -x "$SPARK_HOME/bin/spark-sql" ]]; then
  echo "Spark already exists at $SPARK_HOME"
else
  echo "Downloading Spark ${SPARK_VERSION}..."
  curl -fL "$SPARK_URL" -o "$SPARK_TGZ"

  echo "Extracting to $SPARK_PARENT_DIR..."
  tar -xzf "$SPARK_TGZ" -C "$SPARK_PARENT_DIR"

  if [[ -e "$SPARK_HOME" ]]; then
    echo "SPARK_HOME already exists at $SPARK_HOME; leaving it untouched."
  else
    mv "$SPARK_PARENT_DIR/spark-${SPARK_VERSION}-bin-hadoop3" "$SPARK_HOME"
  fi
fi

echo
echo "Add this to your shell profile if you want it permanent:"
echo "export SPARK_HOME=\"$SPARK_HOME\""
echo "export PATH=\"\$SPARK_HOME/bin:\$PATH\""
echo
echo "Verify with:"
echo "spark-sql --version"
