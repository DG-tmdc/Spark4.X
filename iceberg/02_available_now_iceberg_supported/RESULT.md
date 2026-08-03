# Observed result: PASS

Tested on Spark 4.1.2 with Kafka/Redpanda as the source and Iceberg 1.11.0 as
the sink.

- Spark application: `app-20260803182342-0004`
- Query: `available_now_iceberg_supported`
- Exit status: 0
- Iceberg snapshot operation: `append`
- Rows added by epoch 0: 1800
- Driver state after the update: exited successfully

The duplicate `event_id` values in this table come from restarting the demo
producer, which restarts its application-level counter. They do not indicate a
replayed Kafka offset. This claim verifies bounded execution and successful
Iceberg output, not checkpoint recovery; claim 08 tracks Kafka offsets for that
separate test.
