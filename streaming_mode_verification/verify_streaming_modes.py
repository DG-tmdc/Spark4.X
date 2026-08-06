#!/usr/bin/env python3
import os

from pyspark.sql import SparkSession


MODE = os.environ.get("VERIFY_MODE", "microbatch")
SINK = os.environ.get("VERIFY_SINK", "iceberg")
INPUT_TOPIC = os.environ.get("INPUT_TOPIC", "sdp-input")
OUTPUT_TOPIC = os.environ.get("OUTPUT_TOPIC", f"verify-{MODE}-output")
CHECKPOINT_ROOT = os.environ.get(
    "CHECKPOINT_ROOT", "/checkpoints/streaming-mode-verification"
)
CHECKPOINT = f"{CHECKPOINT_ROOT}/{MODE}-{SINK}"
TABLE = os.environ.get("VERIFY_TABLE", f"iceberg.sdp.verify_{MODE}_{SINK}")


spark = SparkSession.builder.appName(
    f"StreamingModeVerification-{MODE}-{SINK}"
).getOrCreate()
spark.sparkContext.setLogLevel("WARN")

print(f"VERIFY mode={MODE} sink={SINK}", flush=True)
print(f"VERIFY checkpoint={CHECKPOINT}", flush=True)

kafka_events = (
    spark.readStream.format("kafka")
    .option("kafka.bootstrap.servers", "redpanda:9092")
    .option("subscribe", INPUT_TOPIC)
    .option("startingOffsets", "latest")
    .option("failOnDataLoss", "false")
    .load()
)
kafka_events.createOrReplaceTempView("verify_kafka_events")

# Pipe SQL is kept identical across experiments so only trigger/sink support changes.
transformed = spark.sql(
    """
    FROM verify_kafka_events
    |> SELECT
         CAST(get_json_object(CAST(value AS STRING), '$.event_id') AS BIGINT) AS event_id,
         CAST(get_json_object(CAST(value AS STRING), '$.bucket') AS INT) AS bucket,
         get_json_object(CAST(value AS STRING), '$.message') AS message,
         timestamp AS event_ts
    |> WHERE event_id IS NOT NULL
    |> SELECT
         event_id,
         bucket,
         message,
         length(message) AS message_len,
         upper(message) AS message_upper,
         event_ts
    """
)

assert transformed.isStreaming
print("VERIFY physical plan follows", flush=True)
transformed.explain(True)

if SINK == "iceberg":
    spark.sql(
        f"""
        CREATE TABLE IF NOT EXISTS {TABLE} (
          event_id BIGINT,
          bucket INT,
          message STRING,
          message_len INT,
          message_upper STRING,
          event_ts TIMESTAMP
        ) USING iceberg
        """
    )
    writer = (
        transformed.writeStream.queryName(f"verify_{MODE}_{SINK}")
        .format("iceberg")
        .option("checkpointLocation", CHECKPOINT)
    )
else:
    output = transformed.selectExpr(
        "CAST(event_id AS STRING) AS key",
        "to_json(named_struct("
        "'event_id', event_id, "
        "'bucket', bucket, "
        "'message', message, "
        "'message_len', message_len, "
        "'message_upper', message_upper, "
        "'event_ts', CAST(event_ts AS STRING))) AS value",
    )
    writer = (
        output.writeStream.queryName(f"verify_{MODE}_{SINK}")
        .format("kafka")
        .option("kafka.bootstrap.servers", "redpanda:9092")
        .option("topic", OUTPUT_TOPIC)
        .option("checkpointLocation", CHECKPOINT)
    )

if MODE == "microbatch":
    query = writer.outputMode("append").trigger(processingTime="5 seconds")
elif MODE == "continuous":
    query = writer.outputMode("append").trigger(continuous="5 seconds")
elif MODE == "rtm":
    # Spark 4.1.2 has Trigger.RealTime on the JVM but not in the native PySpark API.
    trigger = spark.sparkContext._jvm.org.apache.spark.sql.streaming.Trigger.RealTime(
        "10 seconds"
    )
    writer._jwrite = writer._jwrite.outputMode("update").trigger(trigger)
    query = writer
else:
    raise ValueError(f"Unknown VERIFY_MODE: {MODE}")

if SINK == "iceberg":
    streaming_query = query.toTable(TABLE)
else:
    streaming_query = query.start()

print(
    f"VERIFY started id={streaming_query.id} name={streaming_query.name}", flush=True
)
streaming_query.awaitTermination()
