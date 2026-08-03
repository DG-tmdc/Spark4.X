# Checkpoint Restart Is Incremental: Supported

Claim: restarting with the same checkpoint resumes from committed Kafka offsets
instead of replaying the complete topic.

Run, record the target count, stop, allow new events, and run again:

```bash
make -C .. checkpoint-restart DRIVER_NAME=iceberg-claim-checkpoint
make -C .. stop DRIVER_NAME=iceberg-claim-checkpoint
make -C .. checkpoint-restart DRIVER_NAME=iceberg-claim-checkpoint
```

Expected: old event IDs are not appended a second time.
