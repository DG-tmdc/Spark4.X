# Observed result: PASS

Spark 4.1.2 accepted a stateful aggregation with Iceberg `complete` output mode.

- Spark application: `app-20260803183918-0012`
- Query ID: `292b9810-fc0a-4d4b-bed2-ef3da8e113a5`
- Driver state: running
- First table observation: bucket counts 4, 5, 4, 4
- Second observation: four rows with count 10 in every bucket

The table remained one row per bucket while values changed, demonstrating
complete-result replacement rather than append behavior.
