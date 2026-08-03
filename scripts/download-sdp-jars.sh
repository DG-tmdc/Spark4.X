#!/usr/bin/env bash
set -euo pipefail

ROOT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
JARS_DIR="${ROOT_DIR}/deps/iceberg-jars"
ICEBERG_VERSION="${ICEBERG_VERSION:-1.11.0}"
POSTGRES_VERSION="${POSTGRES_VERSION:-42.7.4}"

mkdir -p "$JARS_DIR"

download() {
  local file="$1"
  local url="$2"

  if [[ -f "$JARS_DIR/$file" ]]; then
    echo "Already present: $file"
    return 0
  fi

  echo "Downloading $file..."
  curl -fL --retry 5 --retry-delay 2 "$url" -o "$JARS_DIR/$file"
}

download "iceberg-spark-runtime-4.1_2.13-${ICEBERG_VERSION}.jar" \
  "https://repo1.maven.org/maven2/org/apache/iceberg/iceberg-spark-runtime-4.1_2.13/${ICEBERG_VERSION}/iceberg-spark-runtime-4.1_2.13-${ICEBERG_VERSION}.jar"
download "iceberg-aws-bundle-${ICEBERG_VERSION}.jar" \
  "https://repo1.maven.org/maven2/org/apache/iceberg/iceberg-aws-bundle/${ICEBERG_VERSION}/iceberg-aws-bundle-${ICEBERG_VERSION}.jar"
download "postgresql-${POSTGRES_VERSION}.jar" \
  "https://repo1.maven.org/maven2/org/postgresql/postgresql/${POSTGRES_VERSION}/postgresql-${POSTGRES_VERSION}.jar"

echo "Jars are ready under ${JARS_DIR}"

