# Iceberg Empty-Offset TODO

## Problem

The Pipe SQL pipeline currently uses Apache Iceberg 1.11.0. An SDP update runs
streaming flows with `Trigger.AvailableNow`. When an Iceberg streaming source has
no offset newer than its starting offset, Iceberg returns `null` from
`latestOffset(...)` and then dereferences it in
`SparkMicroBatchStream.prepareForTriggerAvailableNow()`.

The resulting failure is:

```text
Cannot invoke "org.apache.iceberg.spark.source.StreamingOffset.json()"
because "this.lastOffsetForTriggerAvailableNow" is null
```

This is an Iceberg connector defect. An incremental pipeline update with no new
rows should complete successfully instead of failing.

## Current Demo Mitigation

- The producer writes its first Kafka event immediately.
- A new `raw_events` checkpoint starts at Kafka's `earliest` offset so startup
  does not skip events produced just before the pipeline captures its end offset.
- Existing checkpoints continue from their recorded Kafka offsets; Spark ignores
  `startingOffsets` after a checkpoint has been created.

These measures make the demo startup deterministic, but they do not eliminate
the connector defect. A later SDP update can still encounter it if no new
Iceberg data is available.

## Permanent Fix

- Upgrade to an Iceberg runtime release that safely handles an empty
  `AvailableNow` offset, after verifying the fix against Spark 4.1.x.
- If no fixed release is available, build a patched Iceberg runtime where
  `prepareForTriggerAvailableNow()` handles a `null` latest offset as no progress
  instead of calling `json()` on it.
- Add a regression test that runs the pipeline twice without producing data
  between updates. Both updates must complete successfully.

Do not treat deleting checkpoints as the permanent fix. Checkpoint deletion
resets progress and can replay data; it only masks the empty-offset condition.
