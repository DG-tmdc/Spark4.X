# Update Output Mode to Iceberg: Unsupported

Claim: the Spark Iceberg sink does not support Structured Streaming's `update`
output mode.

```bash
make -C .. update-mode DRIVER_NAME=iceberg-claim-update-mode
```

Expected: query startup rejects the output mode.
