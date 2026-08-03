# SDP Streaming Table Update Is Bounded

Claim: `CREATE STREAMING TABLE` is incremental, while one open-source
`spark-pipelines run` invocation processes an AvailableNow-style update and exits.

```bash
make -C .. sdp-bounded DRIVER_NAME=iceberg-claim-sdp
make -C .. logs DRIVER_NAME=iceberg-claim-sdp
```

Expected: `iceberg.sdp.claim_sdp_events` receives rows, the run reports
`COMPLETED`, and the driver exits with status 0 rather than remaining active.
