#!/usr/bin/env bash
set -euo pipefail

docker run --rm \
  --network spark40-lakehouse \
  --entrypoint trino \
  -v "$PWD/sql:/sql" \
  trinodb/trino:482 \
  --server http://trino:8080 \
  --catalog iceberg \
  --schema lakehouse \
  -f /sql/cloudevents_variant_query.sql
