#!/usr/bin/env bash
set -euo pipefail

ROOT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"

docker compose -f "$ROOT_DIR/docker-compose.rtm.yml" up -d --build \
  redpanda postgres redpanda-init producer \
  spark-master spark-worker-1 spark-worker-2 \
  spark-driver-groupby spark-driver-narrow

echo "RTM stack is starting."
echo "Spark master UI: http://localhost:8080"
echo "GroupBy Spark UI: http://localhost:4040"
echo "Narrow Spark UI: http://localhost:4041"
echo "Postgres: localhost:5432"
echo "Consume output: ./scripts/rtm-query.sh"
