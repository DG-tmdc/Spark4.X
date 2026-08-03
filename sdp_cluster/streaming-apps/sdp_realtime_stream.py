#!/usr/bin/env python3
import os

from pyspark.sql import SparkSession
from pyspark.sql.functions import (
    broadcast,
    col,
    coalesce,
    concat,
    count,
    current_timestamp,
    date_trunc,
    from_json,
    length,
    lit,
    max as spark_max,
    sum as spark_sum,
    upper,
)
from pyspark.sql.types import IntegerType, LongType, StringType, StructField, StructType


APP_NAME = os.environ.get("APP_NAME", "sdp-realtime")
BOOTSTRAP_SERVERS = os.environ.get("KAFKA_BOOTSTRAP_SERVERS", "redpanda:9092")
INPUT_TOPIC = os.environ.get("INPUT_TOPIC", "sdp-input")
CHECKPOINT_ROOT = os.environ.get("CHECKPOINT_ROOT", "/tmp/sdp-realtime-checkpoints")

EVENT_SCHEMA = StructType(
    [
        StructField("event_id", LongType(), nullable=True),
        StructField("bucket", IntegerType(), nullable=True),
        StructField("message", StringType(), nullable=True),
    ]
)


def build_spark() -> SparkSession:
    spark = (
        SparkSession.builder.appName(APP_NAME)
        .config("spark.sql.shuffle.partitions", os.environ.get("SPARK_SHUFFLE_PARTITIONS", "4"))
        .config("spark.ui.showConsoleProgress", "true")
        .getOrCreate()
    )
    spark.sparkContext.setLogLevel(os.environ.get("SPARK_LOG_LEVEL", "WARN"))
    return spark


def ensure_tables(spark: SparkSession) -> None:
    spark.sql("CREATE NAMESPACE IF NOT EXISTS sdp")
    spark.sql(
        """
        CREATE TABLE IF NOT EXISTS sdp.enriched_events (
          event_id BIGINT,
          bucket INT,
          bucket_label STRING,
          priority INT,
          message STRING,
          message_len INT,
          message_upper STRING,
          event_minute TIMESTAMP,
          event_ts TIMESTAMP,
          ingested_at TIMESTAMP,
          event_key STRING
        )
        USING iceberg
        """
    )
    spark.sql(
        """
        CREATE TABLE IF NOT EXISTS sdp.bucket_rollup (
          bucket INT,
          bucket_label STRING,
          priority INT,
          event_count BIGINT,
          total_message_len BIGINT,
          latest_event_ts TIMESTAMP
        )
        USING iceberg
        """
    )


def load_bucket_rules(spark: SparkSession):
    rules = (
        spark.read.format("jdbc")
        .option("url", "jdbc:postgresql://postgres:5432/sdp")
        .option("dbtable", "public.bucket_rules")
        .option("user", "sdp")
        .option("password", "sdp")
        .option("driver", "org.postgresql.Driver")
        .load()
        .select(
            col("bucket").cast("int").alias("bucket"),
            col("bucket_label"),
            col("priority").cast("int").alias("priority"),
        )
    )
    rules.cache()
    rules.count()
    return rules


def build_raw_events_stream(spark: SparkSession):
    return (
        spark.readStream.format("kafka")
        .option("kafka.bootstrap.servers", BOOTSTRAP_SERVERS)
        .option("subscribe", INPUT_TOPIC)
        .option("startingOffsets", "latest")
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
    )


def write_enriched_batch(batch_df, _batch_id: int) -> None:
    if batch_df.rdd.isEmpty():
        return
    (
        batch_df.write.format("iceberg")
        .mode("append")
        .saveAsTable("sdp.enriched_events")
    )


def main() -> int:
    spark = build_spark()
    ensure_tables(spark)
    bucket_rules = load_bucket_rules(spark)

    raw_events = build_raw_events_stream(spark)
    enriched_events = (
        raw_events.join(broadcast(bucket_rules), on="bucket", how="left")
        .select(
            col("event_id"),
            col("bucket"),
            col("bucket_label"),
            col("priority"),
            col("message"),
            length(col("message")).alias("message_len"),
            upper(col("message")).alias("message_upper"),
            date_trunc("minute", col("event_ts")).alias("event_minute"),
            col("event_ts"),
            col("ingested_at"),
            concat(
                coalesce(col("bucket_label"), lit("unknown")),
                lit("-"),
                col("event_id").cast("string"),
            ).alias("event_key"),
        )
    )
    bucket_rollup = (
        raw_events.join(broadcast(bucket_rules), on="bucket", how="left")
        .groupBy(col("bucket"), col("bucket_label"), col("priority"))
        .agg(
            count(lit(1)).alias("event_count"),
            spark_sum(length(col("message"))).alias("total_message_len"),
            spark_max(col("event_ts")).alias("latest_event_ts"),
        )
    )

    enriched_query = (
        enriched_events.writeStream.queryName("sdp_enriched_events").outputMode("append")
        .option("checkpointLocation", f"{CHECKPOINT_ROOT}/enriched_events")
        .foreachBatch(write_enriched_batch)
        .start()
    )

    rollup_query = (
        bucket_rollup.writeStream.queryName("sdp_bucket_rollup").outputMode("complete")
        .option("checkpointLocation", f"{CHECKPOINT_ROOT}/bucket_rollup")
        .foreachBatch(
            lambda batch_df, batch_id: (
                batch_df.write.format("iceberg")
                .mode("overwrite")
                .option("overwriteSchema", "true")
                .saveAsTable("sdp.bucket_rollup")
            )
        )
        .start()
    )

    print("Started SDP real-time streaming queries:")
    print(f"- {enriched_query.name}")
    print(f"- {rollup_query.name}")

    spark.streams.awaitAnyTermination()
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
