#!/usr/bin/env sh
set -eu

attempt=1
while [ "$attempt" -le 15 ]; do
  if mc alias set local http://minio:9000 admin password >/dev/null 2>&1; then
    break
  fi
  echo "Waiting for MinIO... attempt $attempt/15"
  attempt=$((attempt + 1))
  sleep 2
done

mc mb -p local/warehouse >/dev/null 2>&1 || true
mc anonymous set private local/warehouse >/dev/null 2>&1 || true
echo "MinIO bucket ready."

