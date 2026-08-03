# Observed result: PASS

Spark 4.1.2 accepted Kafka/Redpanda as both the source and sink for Real-Time
Mode.

- Spark application: `app-20260803183031-0009`
- Query ID: `b734af58-748e-4d35-bb3a-fe5c6b2e441d`
- Driver state: running
- Output topic: `claim-rtm-output`
- Output partition 0 high watermark at observation: 34

The output watermark proves the query emitted records; this is not merely a
successfully constructed but idle query.
