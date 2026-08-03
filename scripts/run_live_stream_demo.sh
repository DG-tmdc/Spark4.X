#!/usr/bin/env bash
set -euo pipefail

ROOT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
SPARK_HOME="${SPARK_HOME:-/Users/divyamgarg/Downloads/spark-4.1.2-bin-hadoop3}"
VENV="${VENV:-/private/tmp/sdp-venv}"

if [[ -f "$VENV/bin/activate" ]]; then
  # shellcheck disable=SC1090
  source "$VENV/bin/activate"
fi

export PATH="$SPARK_HOME/bin:$PATH"
export SPARK_LOCAL_IP="${SPARK_LOCAL_IP:-127.0.0.1}"
export SPARK_LOCAL_HOSTNAME="${SPARK_LOCAL_HOSTNAME:-localhost}"
if [[ -f "$VENV/bin/python" ]]; then
  export PYSPARK_PYTHON="$VENV/bin/python"
  export PYSPARK_DRIVER_PYTHON="$VENV/bin/python"
fi

rm -rf /private/tmp/spark4-live-demo-checkpoints

exec spark-submit "$ROOT_DIR/live_stream_demo.py"
