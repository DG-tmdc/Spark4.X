# Iceberg Streaming Claims Lab

Each numbered folder verifies one positive or negative Spark claim from
`../Iceberg-limitations-sceptically-codex-follow.txt`. The Docker infrastructure
is shared through `docker-compose.yml`; applications and evidence remain isolated
per claim.

```bash
make infra-up
make processing-time
make logs
```

`make infra-up` downloads the versioned Iceberg jars only when they are missing,
starts the shared services, initializes the `iceberg.sdp` namespace, and builds
the Spark claim-runner image. The downloaded jars and runtime checkpoints stay
local and are not committed.

Run only one claim at a time. Long-running Spark applications occupy all four
cores in this local cluster.

| Folder | Claim | Observed |
| --- | --- | --- |
| `01_processing_time_iceberg_supported` | Processing-time micro-batch writes Iceberg | Pass; running and advancing |
| `02_available_now_iceberg_supported` | AvailableNow writes Iceberg and exits | Pass; 1800-row epoch, exit 0 |
| `03_continuous_iceberg_unsupported` | Legacy Continuous cannot write Iceberg | Disproved; Iceberg received rows |
| `04_rtm_iceberg_unsupported` | Spark RTM cannot write Iceberg | Confirmed; sink not in allowlist |
| `05_update_mode_iceberg_unsupported` | Iceberg rejects update output mode | Confirmed; no offsets committed |
| `06_rtm_kafka_supported` | Spark RTM supports Kafka source/sink | Pass; output topic advanced |
| `07_sdp_available_now_bounded` | SDP update is bounded | Pass; flows completed and exited |
| `08_checkpoint_restart_incremental` | Checkpoint restart reads only new offsets | Pass; 78/78 offsets distinct |
| `09_complete_mode_iceberg_supported` | Iceberg complete mode works | Pass; bucket totals replaced |

Each folder contains `README.md`, the smallest runnable claim, and `RESULT.md`
with evidence from the test run. Claim 07 additionally contains its declarative
pipeline spec and SQL transformation.

The important correction found by this lab is claim 03: Spark's legacy
Continuous engine accepted Iceberg 1.11.0 and committed rows when the plan used
ordinary projections. It rejected Pipe SQL's `PipeOperator`, which is a
different limitation.
