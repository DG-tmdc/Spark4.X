# AvailableNow to Iceberg: Supported and Bounded

Claim: `AvailableNow` writes all data captured at query start to Iceberg and
then exits normally.

```bash
make -C .. available-now DRIVER_NAME=iceberg-claim-available-now
```

Expected: rows are committed and the driver exits with status 0.
