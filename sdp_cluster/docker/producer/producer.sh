#!/usr/bin/env sh
set -eu

sleep 15
i=0

while true; do
  i=$((i + 1))
  bucket=$((i % 4))
  message="changed-$i"
  payload=$(printf '{"event_id":%s,"bucket":%s,"message":"%s"}\n' "$i" "$bucket" "$message")
  printf '%s\n' "$payload"
  psql \
    "host=${PGHOST:-postgres} port=${PGPORT:-5432} dbname=${PGDATABASE:-sdp} user=${PGUSER:-sdp} password=${PGPASSWORD:-sdp}" \
    -v ON_ERROR_STOP=1 \
    -c "INSERT INTO public.events_raw (event_id, bucket, message, event_ts)
        VALUES ($i, $bucket, '$message', now())
        ON CONFLICT (event_id) DO UPDATE
        SET bucket = EXCLUDED.bucket,
            message = EXCLUDED.message,
            event_ts = EXCLUDED.event_ts;" >/dev/null
  printf '%s\n' "$payload" | rpk topic produce "${INPUT_TOPIC:-sdp-input}" --brokers "${KAFKA_BOOTSTRAP_SERVERS:-redpanda:9092}" >/dev/null
  sleep 1
done

