# Observed result: CLAIM DISPROVED

On Spark 4.1.2 with Iceberg 1.11.0, the legacy Continuous trigger was accepted,
the query remained running, and the Iceberg table contained 31 rows (event IDs
1445 through 1475) at the observation point.

- Spark application: `app-20260803182708-0006`
- Query: `continuous_iceberg_unsupported`
- Driver state: running
- Iceberg rows observed: 31

An initial version using Pipe SQL was rejected with `Continuous processing does
not support PipeOperator operations`. Replacing only that transformation with
an equivalent ordinary projection allowed Continuous-to-Iceberg to run. The
negative result therefore applies to `PipeOperator` in legacy Continuous mode,
not to the Iceberg sink itself in this dependency combination.
