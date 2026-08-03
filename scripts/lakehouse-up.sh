#!/usr/bin/env bash
set -euo pipefail

docker compose up -d minio iceberg-rest trino

echo "Waiting for MinIO..."
until curl -fsS http://localhost:9000/minio/health/ready >/dev/null; do
  sleep 2
done

echo "Waiting for Trino..."
until curl -fsS http://localhost:8080/v1/info >/dev/null; do
  sleep 2
done

docker compose run --rm minio-init

echo "Lakehouse stack is up."
