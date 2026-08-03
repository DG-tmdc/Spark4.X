-- Bulk seed for larger variant test data.
-- Assumes these tables already exist:
--   iceberg.play.users
--   iceberg.play.events

INSERT INTO iceberg.play.users
SELECT
  id + 1000 AS user_id,
  concat('user_', lpad(cast(id as string), 6, '0')) AS user_name,
  CASE WHEN id % 2 = 0 THEN 'system' ELSE 'eng' END AS tenant,
  parse_json(
    concat(
      '{"tier":"',
      element_at(array('gold', 'silver', 'bronze', 'platinum'), (id % 4) + 1),
      '","country":"',
      element_at(array('IN', 'US', 'DE', 'SG'), (id % 4) + 1),
      '","prefs":{"email":',
      CASE WHEN id % 3 = 0 THEN 'true' ELSE 'false' END,
      ',"sms":',
      CASE WHEN id % 5 = 0 THEN 'true' ELSE 'false' END,
      '}}'
    )
  ) AS profile
FROM range(10000);

INSERT INTO iceberg.play.events
SELECT
  concat('evt-', lpad(cast(t.id as string), 7, '0')) AS event_id,
  t.user_id,
  t.event_type,
  parse_json(
    concat(
      '{"ce_source":"', t.ce_source,
      '","ce_type":"', t.event_type,
      '","x_tenant":"', t.x_tenant,
      '","traceparent":"00-', lpad(cast(t.id as string), 16, '0'), '"}'
    )
  ) AS headers,
  parse_json(
    CASE t.event_type
      WHEN 'click' THEN concat(
        '{"page":"',
        element_at(array('home', 'pricing', 'docs', 'landing'), (t.id % 4) + 1),
        '","button":"',
        element_at(array('buy', 'trial', 'learn-more', 'signup'), (t.id % 4) + 1),
        '"}'
      )
      WHEN 'purchase' THEN concat(
        '{"order_id":',
        cast(900000 + t.id as string),
        ',"amount":',
        cast(100 + (t.id % 900) as string),
        '.00,"currency":"USD"}'
      )
      WHEN 'deploy' THEN concat(
        '{"deployment":{"id":',
        cast(1000 + t.id as string),
        ',"status":"ok"},"region":"',
        element_at(array('ap-south-1', 'us-east-1', 'eu-west-1'), (t.id % 3) + 1),
        '"}'
      )
      WHEN 'heartbeat' THEN concat(
        '{"status":"ok","metrics":{"latency_ms":',
        cast(5 + (t.id % 200) as string),
        ',"retries":',
        cast(t.id % 3 as string),
        '}}'
      )
      ELSE '{"value":"other"}'
    END
  ) AS data,
  TIMESTAMP '2026-07-08 10:00:00' AS event_ts
FROM (
  SELECT
    id,
    (id % 10000) + 1000 AS user_id,
    element_at(array('click', 'purchase', 'deploy', 'heartbeat', 'view'), (id % 5) + 1) AS event_type,
    element_at(array('web', 'shop', 'deploy_service', 'api', 'cron'), (id % 5) + 1) AS ce_source,
    element_at(array('system', 'eng'), (id % 2) + 1) AS x_tenant
  FROM range(50000)
) t;
