# Observed result: EXPECTED REJECTION

Spark created the query but terminated it before committing an epoch because
Iceberg does not implement Structured Streaming `Update` output mode.

- Exit status: 1
- Query ID: `81fa28a7-87a7-4ee2-8682-110c56d812e8`
- Exact cause: `iceberg.sdp.claim_update_mode does not support Update mode`
- Committed Kafka offsets: none

This is distinct from append mode, where only new output rows are committed,
and complete mode, where the full result table is replaced each trigger.
