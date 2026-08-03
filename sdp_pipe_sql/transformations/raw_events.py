from pyspark import pipelines as dp
from pyspark.sql import DataFrame, SparkSession
from pyspark.sql.functions import col, current_timestamp, from_json
from pyspark.sql.types import IntegerType, LongType, StringType, StructField, StructType


spark = SparkSession.active()


EVENT_SCHEMA = StructType(
    [
        StructField("event_id", LongType(), nullable=True),
        StructField("bucket", IntegerType(), nullable=True),
        StructField("message", StringType(), nullable=True),
    ]
)


@dp.table(name="raw_events")
def raw_events() -> DataFrame:
    return (
        spark.readStream.format("kafka")
        .option("kafka.bootstrap.servers", "redpanda:9092")
        .option("subscribe", "sdp-input")
        .option("startingOffsets", "earliest")
        .option("failOnDataLoss", "false")
        .load()
        .select(
            from_json(col("value").cast("string"), EVENT_SCHEMA).alias("event"),
            col("timestamp").alias("event_ts"),
        )
        .select(
            col("event.event_id").alias("event_id"),
            col("event.bucket").alias("bucket"),
            col("event.message").alias("message"),
            col("event_ts"),
            current_timestamp().alias("ingested_at"),
        )
        .withWatermark("event_ts", "10 minutes")
    )
