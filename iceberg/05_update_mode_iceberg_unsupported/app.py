from common.streaming_claim import Claim, run_claim

run_claim(
    Claim(
        name="update_mode_iceberg_unsupported",
        trigger="processing_time",
        output_mode="update",
        table="iceberg.sdp.claim_update_mode",
    )
)
