CREATE STREAMING TABLE claim_sdp_events
AS
FROM STREAM claim_sdp_raw_events
|> WHERE event_id IS NOT NULL
|> SELECT
     event_id,
     bucket,
     message,
     upper(message) AS message_upper,
     event_ts;
