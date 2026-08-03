# SDP Query Patterns

This file shows the two most useful declarative shapes for Spark Declarative Pipelines:

- an always-on streaming ingestion flow from a messaging queue
- a batch-backed materialized view over a Postgres table

## 1. Messaging Queue Ingestion

Use this when data arrives continuously from Kafka, Kinesis, Pub/Sub, or a similar queue.

```python
from pyspark import pipelines as dp
from pyspark.sql import DataFrame, SparkSession
from pyspark.sql.functions import col

spark = SparkSession.active()

@dp.table(name="orders_raw")
def orders_raw() -> DataFrame:
    return (
        spark.readStream.format("kafka")
        .option("kafka.bootstrap.servers", "localhost:9092")
        .option("subscribe", "orders")
        .option("startingOffsets", "earliest")
        .load()
        .select(
            col("timestamp").alias("event_ts"),
            col("key").cast("string").alias("message_key"),
            col("value").cast("string").alias("message_value"),
        )
    )
```

This is the declarative version of “keep reading new messages and append them into a managed table”.

## 2. Postgres Table as a Materialized View

Use this when the source is a relational table and you want the pipeline to maintain a queryable copy.

```python
from pyspark import pipelines as dp
from pyspark.sql import DataFrame, SparkSession

spark = SparkSession.active()

@dp.materialized_view(name="customers_pg")
def customers_pg() -> DataFrame:
    return (
        spark.read.format("jdbc")
        .option("url", "jdbc:postgresql://localhost:5432/app")
        .option("dbtable", "public.customers")
        .option("user", "app")
        .option("password", "app_password")
        .option("driver", "org.postgresql.Driver")
        .load()
    )
```

This is the declarative version of “periodically recompute a table-shaped result from Postgres”.

## 3. Joining Queue Data and Postgres Data

This pattern is common for enrichment pipelines.

```python
from pyspark import pipelines as dp
from pyspark.sql import DataFrame, SparkSession
from pyspark.sql.functions import col, from_json
from pyspark.sql.types import StructType, StructField, LongType, StringType, TimestampType

spark = SparkSession.active()

@dp.materialized_view(name="customers_pg")
def customers_pg() -> DataFrame:
    return spark.read.format("jdbc").option("url", "jdbc:postgresql://localhost:5432/app").option("dbtable", "public.customers").option("user", "app").option("password", "app_password").option("driver", "org.postgresql.Driver").load()

@dp.table(name="orders_raw")
def orders_raw() -> DataFrame:
    order_schema = StructType(
        [
            StructField("order_id", LongType()),
            StructField("customer_id", LongType()),
            StructField("event_ts", TimestampType()),
            StructField("amount", StringType()),
        ]
    )

    return (
        spark.readStream.format("kafka")
        .option("kafka.bootstrap.servers", "localhost:9092")
        .option("subscribe", "orders")
        .load()
        .select(from_json(col("value").cast("string"), order_schema).alias("o"))
        .select("o.*")
    )

@dp.materialized_view(name="orders_enriched")
def orders_enriched() -> DataFrame:
    return (
        spark.table("orders_raw")
        .join(spark.table("customers_pg"), on="customer_id", how="left")
    )
```

## How SDP Executes

- SDP is declarative: you define datasets, not start/stop loops.
- Spark builds a dependency graph from your tables and views.
- The engine then runs the graph as Spark jobs and stages.
- Streaming tables are still incremental under the hood, so yes, the engine still processes data in chunks.
- Materialized views are recomputed in batch-style increments.

## Important Clarification About “Instant” vs “Scheduled Flush”

- SDP itself does not really expose “instant” and “flush at a schedule” as two separate syntax modes.
- What you usually get is:
  - a streaming table for continuously arriving data
  - a materialized view for batch-like refreshes
- If you want a schedule, that is usually handled by the orchestration layer around Spark, not by the query text itself.
