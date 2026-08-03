-- Local namespace for the demo
CREATE NAMESPACE IF NOT EXISTS local.demo;

-- Iceberg table with a Spark variant column
CREATE TABLE IF NOT EXISTS local.demo.variant_events (
  id BIGINT,
  event_name STRING,
  payload VARIANT,
  ingest_ts TIMESTAMP_NTZ
)
USING iceberg;

-- Seed a few rows with nested semi-structured payloads
INSERT INTO local.demo.variant_events
VALUES
  (
    1,
    'click',
    parse_json('{"user":{"id":10,"name":"Ava"},"tags":["poc","spark"],"score":9.5}'),
    current_timestamp()
  ),
  (
    2,
    'purchase',
    parse_json('{"user":{"id":11,"name":"Noah"},"items":[{"sku":"abc","qty":2}],"currency":"USD"}'),
    current_timestamp()
  ),
  (
    3,
    'heartbeat',
    parse_json('{"status":"ok","metrics":{"latency_ms":12,"retries":0}}'),
    current_timestamp()
  );

-- Query the table and extract nested fields from the variant payload
SELECT
  id,
  event_name,
  payload,
  try_variant_get(payload, '$.user.id', 'bigint') AS user_id,
  try_variant_get(payload, '$.user.name', 'string') AS user_name,
  schema_of_variant(payload) AS payload_schema
FROM local.demo.variant_events
ORDER BY id;

-- Show the Iceberg snapshots written by the insert above
SELECT *
FROM local.demo.variant_events.snapshots;
