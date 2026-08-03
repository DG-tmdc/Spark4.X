import os

from pyspark.sql import SparkSession
from pyspark.sql.functions import col, from_json, struct, to_json
from pyspark.sql.types import IntegerType, StringType, StructField, StructType


bootstrap_servers = os.environ.get("KAFKA_BOOTSTRAP_SERVERS", "redpanda:9092")
input_topic = os.environ.get("INPUT_TOPIC", "rtm-input")
output_topic = os.environ.get("OUTPUT_TOPIC", "rtm-output")

spark = (
    SparkSession.builder.appName("Spark4RTMGroupByDemo")
    .config("spark.sql.shuffle.partitions", "2")
    .config("spark.ui.showConsoleProgress", "true")
    .getOrCreate()
)

spark.sparkContext.setLogLevel("WARN")

event_schema = StructType(
    [
        StructField("event_id", IntegerType(), nullable=True),
        StructField("bucket", IntegerType(), nullable=True),
        StructField("message", StringType(), nullable=True),
    ]
)

events = (
    spark.readStream.format("kafka")
    .option("kafka.bootstrap.servers", bootstrap_servers)
    .option("subscribe", input_topic)
    .option("startingOffsets", "latest")
    .load()
    .selectExpr("CAST(value AS STRING) AS raw_value")
    .select(from_json(col("raw_value"), event_schema).alias("event"))
    .select("event.*")
)

bucket_counts = events.groupBy("bucket").count()

query = (
    bucket_counts.select(
        to_json(struct(col("bucket"), col("count"))).alias("value")
    )
    .writeStream.format("kafka")
    .option("kafka.bootstrap.servers", bootstrap_servers)
    .option("topic", output_topic)
    .option("checkpointLocation", "/tmp/spark4-rtm-checkpoints-groupby")
    .outputMode("update")
    .start()
)

query.awaitTermination()
