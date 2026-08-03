from pyspark import pipelines as dp
from pyspark.sql import DataFrame, SparkSession
from pyspark.sql.functions import col, from_json
from pyspark.sql.types import IntegerType, LongType, StringType, StructField, StructType


spark = SparkSession.active()
schema = StructType(
    [
        StructField("event_id", LongType()),
        StructField("bucket", IntegerType()),
        StructField("message", StringType()),
    ]
)


@dp.table(name="claim_sdp_raw_events")
def raw_events() -> DataFrame:
    return (
        spark.readStream.format("kafka")
        .option("kafka.bootstrap.servers", "redpanda:9092")
        .option("subscribe", "sdp-input")
        .option("startingOffsets", "earliest")
        .load()
        .select(
            from_json(col("value").cast("string"), schema).alias("event"),
            col("timestamp").alias("event_ts"),
        )
        .select("event.*", "event_ts")
    )
