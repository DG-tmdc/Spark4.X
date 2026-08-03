# Spark 4.1 RTM to Iceberg: Unsupported

Claim: Iceberg is not in Spark RTM's sink allowlist.

```bash
make -C .. rtm-iceberg DRIVER_NAME=iceberg-claim-rtm-iceberg
```

Expected: query startup fails with an RTM sink or allowlist error.
