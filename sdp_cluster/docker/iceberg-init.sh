#!/usr/bin/env sh
set -eu

attempt=1
while [ "$attempt" -le 30 ]; do
  if trino --server http://trino:8080 --catalog iceberg --execute "SELECT 1" >/dev/null 2>&1; then
    break
  fi
  echo "Waiting for Trino... attempt $attempt/30"
  attempt=$((attempt + 1))
  sleep 2
done

trino --server http://trino:8080 --catalog iceberg --execute "CREATE SCHEMA IF NOT EXISTS sdp" >/dev/null
echo "Iceberg namespace ready."
