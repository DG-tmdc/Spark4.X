# Legacy Continuous Processing to Iceberg: Claimed Unsupported

Claim: Iceberg does not implement Spark's experimental continuous writer.

```bash
make -C .. continuous-iceberg DRIVER_NAME=iceberg-claim-continuous
```

Observed: the claim is false for Spark 4.1.2 with Iceberg 1.11.0 when using an
ordinary projection. See `RESULT.md`. Pipe SQL itself remains unsupported by
the legacy Continuous engine.
