CREATE TABLE IF NOT EXISTS public.events_raw (
  event_id BIGINT PRIMARY KEY,
  bucket INT NOT NULL,
  message TEXT NOT NULL,
  event_ts TIMESTAMPTZ NOT NULL,
  ingested_at TIMESTAMPTZ NOT NULL DEFAULT now()
);

CREATE TABLE IF NOT EXISTS public.bucket_rules (
  bucket INT PRIMARY KEY,
  bucket_label TEXT NOT NULL,
  priority INT NOT NULL
);

INSERT INTO public.bucket_rules (bucket, bucket_label, priority)
VALUES
  (0, 'alpha', 10),
  (1, 'beta', 20),
  (2, 'gamma', 30),
  (3, 'delta', 40)
ON CONFLICT (bucket) DO UPDATE
SET bucket_label = EXCLUDED.bucket_label,
    priority = EXCLUDED.priority;

