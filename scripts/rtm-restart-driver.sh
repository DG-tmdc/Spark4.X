#!/usr/bin/env bash
set -euo pipefail

ROOT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
SERVICE="${1:-spark-driver-groupby}"

docker compose -f "$ROOT_DIR/docker-compose.rtm.yml" up -d --no-deps --build --force-recreate "$SERVICE"
