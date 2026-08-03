from pyspark import pipelines as dp
from pyspark.sql import DataFrame, SparkSession
from pyspark.sql.functions import col


spark = SparkSession.active()


@dp.table(name="raw_rate_events")
def raw_rate_events() -> DataFrame:
    return (
        spark.readStream.format("rate")
        .option("rowsPerSecond", 20)
        .load()
        .select(
            col("timestamp").alias("event_ts"),
            col("value").cast("long").alias("event_id"),
            (col("value") % 4).cast("int").alias("bucket"),
        )
    )


@dp.materialized_view(name="bucket_counts")
def bucket_counts() -> DataFrame:
    return (
        spark.table("raw_rate_events")
        .groupBy("bucket")
        .count()
        .orderBy("bucket")
    )


@dp.materialized_view(name="recent_event_ids")
def recent_event_ids() -> DataFrame:
    return (
        spark.table("raw_rate_events")
        .select("event_id", "bucket", "event_ts")
        .orderBy(col("event_id").desc())
    )

