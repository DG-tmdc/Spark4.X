# Complete Output Mode to Iceberg: Supported

Claim: Iceberg accepts `complete` output mode for a streaming aggregation and
replaces the target contents on each non-empty micro-batch.

```bash
make -C .. complete-mode DRIVER_NAME=iceberg-claim-complete
```

Expected: the application remains running and the table contains one row per
bucket with changing counts.
