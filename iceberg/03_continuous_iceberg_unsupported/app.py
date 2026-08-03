from common.streaming_claim import Claim, run_claim

run_claim(
    Claim(
        name="continuous_iceberg_unsupported",
        trigger="continuous",
        table="iceberg.sdp.claim_continuous",
        use_pipe_sql=False,
    )
)
