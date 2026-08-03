#!/usr/bin/env sh
set -eu

until curl -fsS http://redpanda:9644/v1/status/ready >/dev/null 2>&1; do
  echo "Waiting for Redpanda..."
  sleep 2
done

rpk topic create rtm-input rtm-output --brokers redpanda:9092 || true
echo "Topics ready."
