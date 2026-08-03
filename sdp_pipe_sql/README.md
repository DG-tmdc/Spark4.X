# SDP Pipe SQL Demo

This folder is a minimal Spark Declarative Pipelines example.

It keeps the same data flow as `sdp_cluster`:

- Redpanda / Kafka as the input source
- Postgres for bucket rules
- Iceberg REST + MinIO for the outputs
- Spark standalone cluster for execution

Files:

- `spark-pipeline.yml`: pipeline spec
- `transformations/raw_events.py`: Kafka source table
- `pipelines/pipeline.sql`: pipe SQL streaming tables

The intended launch shape is the same as the existing SDP cluster:

- a Spark pipelines runner reads the spec
- Spark executes the SQL pipeline into streaming tables

To run it against the existing clean cluster:

```bash
make up
```

The producer starts emitting immediately. The pipeline runner waits three
seconds by default so the input topic has initial events; override this with
`PIPELINE_START_DELAY=<seconds>` when invoking `make`.

This folder now matches the main SDP cluster pattern:

- Python declares the Kafka source table
- SQL declares the downstream streaming tables

Notes:

- `bucket_rollup` is now an append-only streaming table, not an aggregate.
- That keeps the pipeline legal for Spark streaming output and still writes into Iceberg.
- If you want a true rollup count/sum table later, that needs a separate stateful path.
- See `ICEBERG_TODO.md` for the Iceberg 1.11.0 empty-offset issue and permanent-fix plan.

Useful commands:

```bash
make infra-up
make streams-up
make query-groupby
make query-narrow
make down
```
