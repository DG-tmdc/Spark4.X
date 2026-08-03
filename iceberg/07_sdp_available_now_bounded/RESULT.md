# Observed result: PASS

The supported `spark-pipelines run --spec ...` invocation loaded both pipeline
definitions, ran each flow, and exited successfully.

- `iceberg.sdp.claim_sdp_raw_events`: completed
- `iceberg.sdp.claim_sdp_events`: completed
- Overall run: completed
- Exit status: 0
- Destination rows after the run: 2421

The CLI rejects combining its internal Spark Connect remote with `--master`.
Therefore this local SDP update does not register a permanent application on
the standalone Spark master. It is a bounded pipeline update, not an always-on
RTM or Structured Streaming service.
