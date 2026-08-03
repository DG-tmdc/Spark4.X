# Observed result: EXPECTED REJECTION

Spark 4.1.2 rejected the Iceberg sink before starting the Real-Time Mode query.

- Spark application: `app-20260803182811-0007`
- Exit status: 1
- Error class: `STREAMING_REAL_TIME_MODE.OPERATOR_OR_SINK_NOT_IN_ALLOWLIST`
- Rejected sink: `org.apache.iceberg.spark.source.SparkTable`

Spark states that the allowlist check can be disabled with
`spark.sql.streaming.realTimeMode.allowlistCheck=false`, but explicitly marks
that as running at the user's own risk. This experiment leaves the safety check
enabled and confirms that Iceberg is not a supported RTM sink.
