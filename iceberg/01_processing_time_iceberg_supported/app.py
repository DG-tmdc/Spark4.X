from common.streaming_claim import Claim, run_claim

run_claim(
    Claim(
        name="processing_time_iceberg_supported",
        trigger="processing_time",
        table="iceberg.sdp.claim_processing_time",
    )
)
