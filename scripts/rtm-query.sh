#!/usr/bin/env bash
set -euo pipefail

ROOT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
TOPIC="${RTM_TOPIC:-${1:-rtm-output}}"

docker compose -f "$ROOT_DIR/docker-compose.rtm.yml" exec redpanda \
  sh -lc "rpk topic consume \"$TOPIC\" -n 20 --offset end"
