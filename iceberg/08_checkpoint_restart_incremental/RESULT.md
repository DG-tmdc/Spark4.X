# Observed result: PASS

The test persists Kafka partition/offset alongside each Iceberg row so replay
can be measured independently of the demo producer's reusable `event_id`.

- Run 1: 21 rows, 21 distinct offsets, offset range 2517 through 2537
- Driver stopped while Redpanda continued producing
- Run 2 used the same query ID and checkpoint
- Run 2 observation: 78 rows, 78 distinct offsets, range 2517 through 2594

The table grew by 57 new offsets and retained exactly one row per observed
partition/offset. This confirms that Spark's checkpoint, not Iceberg itself,
tracks source progress and resumes incrementally after driver restart.
