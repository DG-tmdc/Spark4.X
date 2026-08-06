SET 'execution.runtime-mode' = 'streaming';
SET 'execution.checkpointing.interval' = '5 s';
SET 'execution.checkpointing.mode' = 'EXACTLY_ONCE';
SET 'execution.checkpointing.storage' = 'jobmanager';
SET 'table.dml-sync' = 'false';

CREATE CATALOG iceberg_catalog WITH (
  'type' = 'iceberg',
  'catalog-impl' = 'org.apache.iceberg.rest.RESTCatalog',
  'uri' = 'http://iceberg-rest:8181',
  'warehouse' = 's3://warehouse/',
  'io-impl' = 'org.apache.iceberg.aws.s3.S3FileIO',
  's3.endpoint' = 'http://minio:9000',
  's3.access-key-id' = 'admin',
  's3.secret-access-key' = 'password',
  's3.path-style-access' = 'true',
  's3.region' = 'us-east-1'
);

CREATE DATABASE IF NOT EXISTS iceberg_catalog.sdp;

CREATE TABLE IF NOT EXISTS iceberg_catalog.sdp.flink_events (
  event_id BIGINT,
  bucket_id INT,
  bucket_label STRING,
  original_message STRING,
  transformed_message STRING,
  message_length INT,
  kafka_timestamp TIMESTAMP_LTZ(3),
  processed_at TIMESTAMP_LTZ(3)
) WITH (
  'format-version' = '2',
  'write.format.default' = 'parquet'
);

CREATE TABLE IF NOT EXISTS iceberg_catalog.sdp.flink_bucket_current (
  bucket_id INT,
  bucket_label STRING,
  latest_event_id BIGINT,
  latest_message STRING,
  latest_transformed_message STRING,
  latest_message_length INT,
  kafka_timestamp TIMESTAMP_LTZ(3),
  processed_at TIMESTAMP_LTZ(3),
  PRIMARY KEY (bucket_id) NOT ENFORCED
) WITH (
  'format-version' = '2',
  'write.format.default' = 'parquet',
  'write.upsert.enabled' = 'true'
);

CREATE TEMPORARY TABLE kafka_events (
  event_id BIGINT,
  bucket INT,
  message STRING,
  kafka_timestamp TIMESTAMP_LTZ(3) METADATA FROM 'timestamp',
  WATERMARK FOR kafka_timestamp AS kafka_timestamp - INTERVAL '5' SECOND
) WITH (
  'connector' = 'kafka',
  'topic' = 'sdp-input',
  'properties.bootstrap.servers' = 'redpanda:9092',
  'properties.group.id' = 'flink-iceberg-example-v1',
  'properties.auto.offset.reset' = 'earliest',
  'scan.startup.mode' = 'group-offsets',
  'format' = 'json',
  'json.fail-on-missing-field' = 'false',
  'json.ignore-parse-errors' = 'false'
);

INSERT INTO iceberg_catalog.sdp.flink_events
SELECT
  event_id,
  bucket AS bucket_id,
  CONCAT('bucket-', CAST(bucket AS STRING)) AS bucket_label,
  message AS original_message,
  UPPER(message) AS transformed_message,
  CHAR_LENGTH(message) AS message_length,
  kafka_timestamp,
  CURRENT_TIMESTAMP AS processed_at
FROM kafka_events;

INSERT INTO iceberg_catalog.sdp.flink_bucket_current
SELECT
  bucket_id,
  bucket_label,
  event_id AS latest_event_id,
  original_message AS latest_message,
  transformed_message AS latest_transformed_message,
  message_length AS latest_message_length,
  kafka_timestamp,
  CURRENT_TIMESTAMP AS processed_at
FROM (
  SELECT
    event_id,
    bucket AS bucket_id,
    CONCAT('bucket-', CAST(bucket AS STRING)) AS bucket_label,
    message AS original_message,
    UPPER(message) AS transformed_message,
    CHAR_LENGTH(message) AS message_length,
    kafka_timestamp,
    ROW_NUMBER() OVER (
      PARTITION BY bucket
      ORDER BY kafka_timestamp DESC, event_id DESC
    ) AS rn
  FROM kafka_events
)
WHERE rn = 1;
