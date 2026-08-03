CREATE NAMESPACE IF NOT EXISTS rtm;

CREATE TEMPORARY VIEW postgres_events
AS
SELECT
  event_id,
  bucket,
  message,
  event_ts,
  ingested_at
FROM postgres.public.events_raw;

CREATE TEMPORARY VIEW bucket_rules
AS
SELECT
  bucket,
  bucket_label,
  priority
FROM postgres.public.bucket_rules;

CREATE MATERIALIZED VIEW rtm.enriched_events
AS
SELECT
  e.event_id,
  e.bucket,
  r.bucket_label,
  r.priority,
  e.message,
  length(e.message) AS message_len,
  upper(e.message) AS message_upper,
  date_trunc('minute', e.event_ts) AS event_minute,
  e.event_ts,
  e.ingested_at,
  concat(r.bucket_label, '-', cast(e.event_id AS string)) AS event_key
FROM postgres_events e
LEFT JOIN bucket_rules r
  ON e.bucket = r.bucket;

-- todo:// need to check how to update the streams logic w/o restarting spark cluster.
CREATE MATERIALIZED VIEW rtm.bucket_rollup
AS
SELECT
  bucket,
  bucket_label,
  priority,
  count(*) AS event_count,
  sum(message_len) AS total_message_len,
  max(event_ts) AS latest_event_ts
FROM rtm.enriched_events
GROUP BY bucket, bucket_label, priority;
