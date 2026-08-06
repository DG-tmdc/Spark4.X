# Streaming Mode Verification

This harness verifies Spark 4.1.2 streaming-mode claims against the repository's
Redpanda and Iceberg 1.11.0 stack. Every experiment uses the same Kafka source
and Pipe SQL projection; only the trigger and sink change.

Start the shared infrastructure first:

```bash
make -C ../sdp_cluster infra-up
```

Run one experiment at a time because Spark RTM reserves executor tasks for its
long-running batch.

## Processing-time micro-batch to Iceberg

```bash
make microbatch-up
make logs
```

Expected: the application remains running and
`iceberg.sdp.verify_microbatch_iceberg` advances every five seconds.

## Legacy Continuous Processing to Iceberg

```bash
make continuous-iceberg DRIVER_NAME=sdp-verify-continuous
make logs DRIVER_NAME=sdp-verify-continuous
```

Expected: Spark rejects Pipe SQL's `PipeOperator` in legacy Continuous mode.
An equivalent ordinary projection can write to Iceberg with this dependency
combination; see `../iceberg/03_continuous_iceberg_unsupported/RESULT.md`.

## Spark 4.1 RTM to Iceberg

```bash
make rtm-iceberg DRIVER_NAME=sdp-verify-rtm-iceberg
make logs DRIVER_NAME=sdp-verify-rtm-iceberg
```

Expected: Spark rejects Iceberg with a Real-Time Mode sink/allowlist error.

## Spark 4.1 RTM to Redpanda

```bash
make rtm-kafka DRIVER_NAME=sdp-verify-rtm-kafka
make logs DRIVER_NAME=sdp-verify-rtm-kafka
```

Expected: the application remains running on the standalone Spark cluster and
writes transformed records to `verify-rtm-output`.

The RTM experiment uses the JVM `Trigger.RealTime` through Py4J because the
Spark 4.1.2 PySpark `trigger()` API does not expose its own `realTime` keyword.
This verifies the Spark engine capability while making that API limitation
explicit.

Checkpoints are isolated beneath `checkpoints/`. Do not reuse a checkpoint when
changing trigger or sink.
