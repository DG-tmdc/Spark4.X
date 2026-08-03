CREATE SCHEMA IF NOT EXISTS iceberg.lakehouse;

CREATE TABLE IF NOT EXISTS iceberg.lakehouse.cloudevents (
  event_id VARCHAR,
  tenant VARCHAR,
  source VARCHAR,
  type VARCHAR,
  subject VARCHAR,
  event_time TIMESTAMP(3) WITH TIME ZONE,
  msg_headers VARIANT,
  data VARIANT,
  ingest_ts TIMESTAMP(3) WITH TIME ZONE
)
WITH (
  format = 'PARQUET',
  format_version = 3,
  partitioning = ARRAY['tenant', 'day(event_time)']
);

INSERT INTO iceberg.lakehouse.cloudevents VALUES
(
  'evt-0001',
  'system',
  'customer_service',
  'profile_updated',
  'customers/123',
  from_iso8601_timestamp('2026-07-03T10:00:00+05:30'),
  parse_json('{
    "ce_id":"evt-0001",
    "ce_source":"customer_service",
    "ce_type":"profile_updated",
    "x_tenant":"system",
    "content_type":"application/cloudevents+json",
    "traceparent":"00-abc-xyz"
  }'),
  parse_json('{
    "user":{"id":10,"name":"Ava"},
    "tags":["poc","spark","iceberg"],
    "score":9.5
  }'),
  current_timestamp
),
(
  'evt-0002',
  'system',
  'order_service',
  'created',
  'orders/9001',
  from_iso8601_timestamp('2026-07-03T10:02:00+05:30'),
  parse_json('{
    "ce_id":"evt-0002",
    "ce_source":"order_service",
    "ce_type":"created",
    "x_tenant":"system",
    "content_type":"application/cloudevents+json"
  }'),
  parse_json('{
    "order":{"id":9001,"amount":199.99,"currency":"USD"},
    "items":[{"sku":"abc","qty":2},{"sku":"def","qty":1}]
  }'),
  current_timestamp
),
(
  'evt-0003',
  'eng',
  'deploy_service',
  'completed',
  'deployments/42',
  from_iso8601_timestamp('2026-07-03T10:05:00+05:30'),
  parse_json('{
    "ce_id":"evt-0003",
    "ce_source":"deploy_service",
    "ce_type":"completed",
    "x_tenant":"eng",
    "content_type":"application/cloudevents+json"
  }'),
  parse_json('{
    "deployment":{"id":42,"status":"ok","duration_ms":18234},
    "region":"ap-south-1"
  }'),
  current_timestamp
);
