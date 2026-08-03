from common.streaming_claim import Claim, run_claim

run_claim(
    Claim(
        name="available_now_iceberg_supported",
        trigger="available_now",
        starting_offsets="earliest",
        table="iceberg.sdp.claim_available_now",
    )
)
