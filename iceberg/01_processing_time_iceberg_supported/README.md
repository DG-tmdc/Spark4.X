# Processing Time to Iceberg: Supported

Claim: a processing-time Structured Streaming query remains active and commits
new Kafka records to Iceberg in micro-batches.

```bash
make -C .. processing-time
```

Expected: the driver remains running, Spark Master shows one running application,
and `iceberg.sdp.claim_processing_time` keeps advancing.
