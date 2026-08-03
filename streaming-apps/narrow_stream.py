import os

from pyspark.sql import SparkSession
from pyspark.sql.functions import col, concat, lit


bootstrap_servers = os.environ.get("KAFKA_BOOTSTRAP_SERVERS", "redpanda:9092")
input_topic = os.environ.get("INPUT_TOPIC", "rtm-input")
output_topic = os.environ.get("OUTPUT_TOPIC", "rtm-output-narrow")

spark = (
    SparkSession.builder.appName("Spark4RTMNarrowDemo")
    .config("spark.sql.shuffle.partitions", "2")
    .config("spark.ui.showConsoleProgress", "true")
    .getOrCreate()
)

spark.sparkContext.setLogLevel("WARN")

stream = (
    spark.readStream.format("kafka")
    .option("kafka.bootstrap.servers", bootstrap_servers)
    .option("subscribe", input_topic)
    .option("startingOffsets", "latest")
    .load()
    .selectExpr("CAST(value AS STRING) AS value")
    .select(
        col("value"),
        concat(col("value"), lit(" | narrow-transform")).alias("enriched_value"),
    )
)

query = (
    stream.selectExpr("CAST(enriched_value AS STRING) AS value")
    .writeStream.format("kafka")
    .option("kafka.bootstrap.servers", bootstrap_servers)
    .option("topic", output_topic)
    .option("checkpointLocation", "/tmp/spark4-rtm-checkpoints-narrow")
    .start()
)

query.awaitTermination()
