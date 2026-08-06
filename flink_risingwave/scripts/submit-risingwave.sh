#!/bin/sh
set -eu

SCRIPT_DIR=$(CDPATH= cd -- "$(dirname -- "$0")" && pwd)
LAB_DIR=$(CDPATH= cd -- "$SCRIPT_DIR/.." && pwd)

until docker run --rm --network sdp-cluster postgres:16 \
  pg_isready -h risingwave -p 4566 -U root -d dev >/dev/null 2>&1; do
  echo "Waiting for RisingWave..."
  sleep 3
done

docker run --rm --network sdp-cluster \
  -v "$LAB_DIR/risingwave:/sql:ro" \
  postgres:16 psql -v ON_ERROR_STOP=1 -h risingwave -p 4566 -U root -d dev \
  -f /sql/pipeline.sql
