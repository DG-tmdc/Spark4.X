#!/bin/sh
set -eu

jobs=$(curl -fsS http://localhost:8085/jobs/overview | jq -r '.jobs[] | select(.state == "RUNNING" or .state == "RESTARTING" or .state == "CREATED") | .jid')

if [ -z "$jobs" ]; then
  echo "No active Flink jobs."
  exit 0
fi

for job_id in $jobs; do
  curl -fsS -X PATCH "http://localhost:8085/jobs/$job_id?mode=cancel" >/dev/null
  echo "Cancelled Flink job $job_id"
done
