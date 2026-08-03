# Observed result: PASS

Tested on Spark 4.1.2 with Kafka/Redpanda as the source and Iceberg 1.11.0 as
the sink.

- Spark application: `app-20260803182221-0003`
- Query: `processing_time_iceberg_supported`
- First observation: 19 rows, event IDs 1174 through 1192
- Second observation eight seconds later: 38 rows, event IDs 1174 through 1211
- Distinct event IDs at the second observation: 38
- Driver state at both observations: running

This verifies that a processing-time Structured Streaming query can remain
alive and repeatedly append transformed Kafka events to an Iceberg table. The
first two attempts were harness failures (missing driver `AWS_REGION`, then a
partial checkpoint from that aborted epoch); neither was an Iceberg capability
failure. The recorded result is from a clean checkpoint after fixing the shared
launcher.
