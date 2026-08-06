#!/bin/sh
set -eu

docker run --rm --network sdp-cluster postgres:16 \
  psql -h risingwave -p 4566 -U root -d dev -P pager=off -c \
  "SELECT 'source' AS kind, name FROM rw_sources WHERE name = 'kafka_events'
   UNION ALL
   SELECT 'materialized_view', name FROM rw_materialized_views WHERE name = 'transformed_events'
   UNION ALL
   SELECT 'materialized_view', name FROM rw_materialized_views WHERE name = 'bucket_current'
   UNION ALL
   SELECT 'sink', name FROM rw_sinks WHERE name = 'risingwave_events_iceberg'
   UNION ALL
   SELECT 'sink', name FROM rw_sinks WHERE name = 'risingwave_bucket_current_iceberg'
   ORDER BY kind;"
