from pyspark.sql import SparkSession


spark = SparkSession.builder.appName("IcebergClaim-complete-mode").getOrCreate()
spark.sparkContext.setLogLevel("WARN")

source = (
    spark.readStream.format("kafka")
    .option("kafka.bootstrap.servers", "redpanda:9092")
    .option("subscribe", "sdp-input")
    .option("startingOffsets", "latest")
    .load()
)
source.createOrReplaceTempView("complete_kafka_events")

rollup = spark.sql(
    """
    FROM complete_kafka_events
    |> SELECT CAST(get_json_object(CAST(value AS STRING), '$.bucket') AS INT) AS bucket
    |> AGGREGATE count(*) AS event_count GROUP BY bucket
    """
)

table = "iceberg.sdp.claim_complete_mode"
spark.sql(
    f"CREATE TABLE IF NOT EXISTS {table} (bucket INT, event_count BIGINT) USING iceberg"
)
query = (
    rollup.writeStream.format("iceberg")
    .outputMode("complete")
    .trigger(processingTime="5 seconds")
    .option("checkpointLocation", "/checkpoints/complete_mode_iceberg_supported")
    .toTable(table)
)
print(f"CLAIM started id={query.id}", flush=True)
query.awaitTermination()
