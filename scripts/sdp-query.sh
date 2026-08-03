#!/usr/bin/env bash
set -euo pipefail

ROOT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"

docker run --rm \
  --network spark40-lakehouse \
  --entrypoint trino \
  -v "$ROOT_DIR/sql:/sql" \
  trinodb/trino:482 \
  --server http://trino:8080 \
  --catalog iceberg \
  --schema rtm \
  -f /sql/sdp_bucket_rollup_query.sql
