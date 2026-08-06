CREATE SOURCE IF NOT EXISTS kafka_events (
  event_id BIGINT,
  bucket INTEGER,
  message VARCHAR
)
INCLUDE timestamp AS kafka_timestamp
WITH (
  connector = 'kafka',
  topic = 'sdp-input',
  properties.bootstrap.server = 'redpanda:9092',
  scan.startup.mode = 'earliest'
) FORMAT PLAIN ENCODE JSON;

CREATE MATERIALIZED VIEW IF NOT EXISTS transformed_events AS
SELECT
  event_id,
  bucket AS bucket_id,
  'bucket-' || bucket::VARCHAR AS bucket_label,
  message AS original_message,
  UPPER(message) AS transformed_message,
  CHAR_LENGTH(message)::INTEGER AS message_length,
  kafka_timestamp
FROM kafka_events;

CREATE MATERIALIZED VIEW IF NOT EXISTS bucket_current AS
SELECT
  bucket_id,
  bucket_label,
  event_id AS latest_event_id,
  original_message AS latest_message,
  transformed_message AS latest_transformed_message,
  message_length AS latest_message_length,
  kafka_timestamp,
  kafka_timestamp AS processed_at
FROM (
  SELECT
    event_id,
    bucket AS bucket_id,
    'bucket-' || bucket::VARCHAR AS bucket_label,
    message AS original_message,
    UPPER(message) AS transformed_message,
    CHAR_LENGTH(message)::INTEGER AS message_length,
    kafka_timestamp,
    ROW_NUMBER() OVER (
      PARTITION BY bucket
      ORDER BY kafka_timestamp DESC, event_id DESC
    ) AS rn
  FROM kafka_events
)
WHERE rn = 1;

CREATE SINK IF NOT EXISTS risingwave_events_iceberg
FROM transformed_events
WITH (
  connector = 'iceberg',
  type = 'append-only',
  force_append_only = 'true',
  is_exactly_once = 'true',
  catalog.type = 'rest',
  catalog.uri = 'http://iceberg-rest:8181',
  warehouse.path = 's3://warehouse/',
  s3.endpoint = 'http://minio:9000',
  s3.region = 'us-east-1',
  s3.access.key = 'admin',
  s3.secret.key = 'password',
  s3.path.style.access = 'true',
  database.name = 'sdp',
  table.name = 'risingwave_events',
  create_table_if_not_exists = 'true',
  commit_checkpoint_interval = '1'
);

CREATE SINK IF NOT EXISTS risingwave_bucket_current_iceberg
FROM bucket_current
WITH (
  connector = 'iceberg',
  type = 'upsert',
  primary_key = 'bucket_id',
  is_exactly_once = 'true',
  catalog.type = 'rest',
  catalog.uri = 'http://iceberg-rest:8181',
  warehouse.path = 's3://warehouse/',
  s3.endpoint = 'http://minio:9000',
  s3.region = 'us-east-1',
  s3.access.key = 'admin',
  s3.secret.key = 'password',
  s3.path.style.access = 'true',
  database.name = 'sdp',
  table.name = 'risingwave_bucket_current',
  create_table_if_not_exists = 'true',
  commit_checkpoint_interval = '1'
);
