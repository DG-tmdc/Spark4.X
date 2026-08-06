#!/bin/sh
set -eu

until wget -q -O /dev/null http://flink-jobmanager:8081/overview; do
  echo "Waiting for Flink JobManager..."
  sleep 2
done

if wget -qO- http://flink-jobmanager:8081/jobs/overview | grep -Eq 'insert-into_iceberg_catalog.sdp.flink_(events|bucket_current)'; then
  echo "The Flink Kafka-to-Iceberg job is already registered; skipping duplicate submission."
  exit 0
fi

exec /opt/flink/bin/sql-client.sh -f /opt/lab/flink/pipeline.sql
