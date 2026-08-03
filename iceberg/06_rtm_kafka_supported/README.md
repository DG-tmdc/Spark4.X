# Spark 4.1 RTM to Kafka/Redpanda: Supported

Claim: Kafka is a supported source and sink for a stateless Spark 4.1 RTM query.

```bash
make -C .. rtm-kafka DRIVER_NAME=iceberg-claim-rtm-kafka
```

Expected: the application remains running and `claim-rtm-output` advances.
