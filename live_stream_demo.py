#!/usr/bin/env python3
import threading
import time

from pyspark.sql import SparkSession
from pyspark.sql.functions import col


spark = (
    SparkSession.builder.appName("Spark4LiveStreamingDemo")
    .config("spark.sql.shuffle.partitions", "4")
    .config("spark.ui.showConsoleProgress", "true")
    .getOrCreate()
)

spark.sparkContext.setLogLevel("WARN")

events = (
    spark.readStream.format("rate")
    .option("rowsPerSecond", 10)
    .option("numPartitions", 2)
    .load()
    .select(
        col("timestamp").alias("event_ts"),
        col("value").cast("long").alias("event_id"),
        (col("value") % 4).cast("int").alias("bucket"),
    )
)

query = (
    events.filter(col("bucket") < 4)
    .writeStream.outputMode("append")
    .queryName("rtm_events")
    .format("memory")
    .option("truncate", "false")
    .option("numRows", "20")
    .trigger(continuous="1 second")
    .option("checkpointLocation", "/private/tmp/spark4-live-demo-checkpoints")
    .start()
)


def poll_live_rows() -> None:
    while query.isActive:
        time.sleep(3)
        rows = spark.sql(
            "select event_id, bucket, event_ts from rtm_events order by event_id desc limit 10"
        ).collect()
        print("\n=== latest rows ===")
        for row in rows:
            print(row)


poller = threading.Thread(target=poll_live_rows, daemon=True)
poller.start()

spark.streams.awaitAnyTermination()
