from dataclasses import dataclass

from pyspark.sql import SparkSession


@dataclass(frozen=True)
class Claim:
    name: str
    trigger: str
    sink: str = "iceberg"
    output_mode: str = "append"
    starting_offsets: str = "latest"
    table: str | None = None
    output_topic: str | None = None
    use_pipe_sql: bool = True


def run_claim(claim: Claim) -> None:
    spark = SparkSession.builder.appName(f"IcebergClaim-{claim.name}").getOrCreate()
    spark.sparkContext.setLogLevel("WARN")
    checkpoint = f"/checkpoints/{claim.name}"

    print(f"CLAIM name={claim.name}", flush=True)
    print(
        f"CLAIM trigger={claim.trigger} sink={claim.sink} "
        f"output_mode={claim.output_mode}",
        flush=True,
    )
    print(f"CLAIM checkpoint={checkpoint}", flush=True)

    source = (
        spark.readStream.format("kafka")
        .option("kafka.bootstrap.servers", "redpanda:9092")
        .option("subscribe", "sdp-input")
        .option("startingOffsets", claim.starting_offsets)
        .option("failOnDataLoss", "false")
        .load()
    )
    if claim.use_pipe_sql:
        source.createOrReplaceTempView("claim_kafka_events")
        transformed = spark.sql(
            """
            FROM claim_kafka_events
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
    else:
        # Keep trigger/sink compatibility tests free of a PipeOperator node.
        transformed = source.selectExpr(
            "CAST(get_json_object(CAST(value AS STRING), '$.event_id') AS BIGINT) AS event_id",
            "CAST(get_json_object(CAST(value AS STRING), '$.bucket') AS INT) AS bucket",
            "get_json_object(CAST(value AS STRING), '$.message') AS message",
            "length(get_json_object(CAST(value AS STRING), '$.message')) AS message_len",
            "upper(get_json_object(CAST(value AS STRING), '$.message')) AS message_upper",
            "timestamp AS event_ts",
        )
    assert transformed.isStreaming

    if claim.sink == "iceberg":
        if not claim.table:
            raise ValueError("Iceberg claims require a target table")
        spark.sql(
            f"""
            CREATE TABLE IF NOT EXISTS {claim.table} (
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
            transformed.writeStream.queryName(claim.name)
            .format("iceberg")
            .option("checkpointLocation", checkpoint)
        )
    elif claim.sink == "kafka":
        if not claim.output_topic:
            raise ValueError("Kafka claims require an output topic")
        output = transformed.selectExpr(
            "CAST(event_id AS STRING) AS key",
            "to_json(named_struct("
            "'event_id', event_id, "
            "'bucket', bucket, "
            "'message', message, "
            "'message_upper', message_upper, "
            "'event_ts', CAST(event_ts AS STRING))) AS value",
        )
        writer = (
            output.writeStream.queryName(claim.name)
            .format("kafka")
            .option("kafka.bootstrap.servers", "redpanda:9092")
            .option("topic", claim.output_topic)
            .option("checkpointLocation", checkpoint)
        )
    else:
        raise ValueError(f"Unknown sink: {claim.sink}")

    if claim.trigger == "processing_time":
        writer = writer.outputMode(claim.output_mode).trigger(processingTime="5 seconds")
    elif claim.trigger == "available_now":
        writer = writer.outputMode(claim.output_mode).trigger(availableNow=True)
    elif claim.trigger == "continuous":
        writer = writer.outputMode(claim.output_mode).trigger(continuous="5 seconds")
    elif claim.trigger == "real_time":
        trigger = spark.sparkContext._jvm.org.apache.spark.sql.streaming.Trigger.RealTime(
            "10 seconds"
        )
        writer._jwrite = writer._jwrite.outputMode(claim.output_mode).trigger(trigger)
    else:
        raise ValueError(f"Unknown trigger: {claim.trigger}")

    if claim.sink == "iceberg":
        query = writer.toTable(claim.table)
    else:
        query = writer.start()

    print(f"CLAIM started id={query.id} name={query.name}", flush=True)
    query.awaitTermination()
