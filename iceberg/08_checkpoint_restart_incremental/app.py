from pyspark.sql import SparkSession


spark = SparkSession.builder.appName("IcebergClaim-checkpoint-restart").getOrCreate()
spark.sparkContext.setLogLevel("WARN")

events = (
    spark.readStream.format("kafka")
    .option("kafka.bootstrap.servers", "redpanda:9092")
    .option("subscribe", "sdp-input")
    .option("startingOffsets", "latest")
    .option("failOnDataLoss", "false")
    .load()
    .selectExpr(
        "partition AS kafka_partition",
        "offset AS kafka_offset",
        "CAST(get_json_object(CAST(value AS STRING), '$.event_id') AS BIGINT) AS event_id",
        "timestamp AS event_ts",
    )
)

table = "iceberg.sdp.claim_checkpoint_offsets"
spark.sql(
    f"""
    CREATE TABLE IF NOT EXISTS {table} (
      kafka_partition INT,
      kafka_offset BIGINT,
      event_id BIGINT,
      event_ts TIMESTAMP
    ) USING iceberg
    """
)

query = (
    events.writeStream.format("iceberg")
    .queryName("checkpoint_restart_incremental")
    .outputMode("append")
    .trigger(processingTime="5 seconds")
    .option("checkpointLocation", "/checkpoints/checkpoint_restart_incremental")
    .toTable(table)
)
print(f"CLAIM started id={query.id}", flush=True)
query.awaitTermination()
