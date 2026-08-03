#!/usr/bin/env bash
set -euo pipefail

ROOT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
SPARK_HOME="${SPARK_HOME:-/Users/divyamgarg/Downloads/spark-4.1.2-bin-hadoop3}"
VENV="${VENV:-/private/tmp/sdp-venv}"

if [[ -f "$VENV/bin/activate" ]]; then
  # shellcheck disable=SC1090
  source "$VENV/bin/activate"
fi

export PYTHONPATH="$ROOT_DIR/sdp_demo${PYTHONPATH:+:$PYTHONPATH}"
export PATH="$SPARK_HOME/bin:$PATH"
export SPARK_LOCAL_IP="${SPARK_LOCAL_IP:-127.0.0.1}"
export SPARK_LOCAL_HOSTNAME="${SPARK_LOCAL_HOSTNAME:-localhost}"

rm -rf \
  "$ROOT_DIR/sdp_demo/spark-warehouse/raw_rate_events" \
  "$ROOT_DIR/sdp_demo/spark-warehouse/bucket_counts" \
  "$ROOT_DIR/sdp_demo/spark-warehouse/recent_event_ids" \
  "$ROOT_DIR/sdp_demo/pipeline-storage/_checkpoints"

cd "$ROOT_DIR/sdp_demo"
spark-pipelines run --spec "$ROOT_DIR/sdp_demo/spark-pipeline.yml"
