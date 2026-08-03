SELECT
  event_id,
  tenant,
  source,
  type,
  subject,
  CAST(msg_headers['x_tenant'] AS VARCHAR) AS header_tenant,
  CAST(msg_headers['ce_source'] AS VARCHAR) AS header_source,
  CAST(msg_headers['ce_type'] AS VARCHAR) AS header_type,
  CAST(data['user']['name'] AS VARCHAR) AS user_name,
  CAST(data['order']['id'] AS BIGINT) AS order_id,
  CAST(data['deployment']['status'] AS VARCHAR) AS deployment_status,
  variant_is_null(msg_headers['missing']) AS missing_header_is_variant_null
FROM iceberg.lakehouse.cloudevents
ORDER BY event_id;
