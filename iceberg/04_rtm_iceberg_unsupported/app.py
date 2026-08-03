from common.streaming_claim import Claim, run_claim

run_claim(
    Claim(
        name="rtm_iceberg_unsupported",
        trigger="real_time",
        output_mode="update",
        table="iceberg.sdp.claim_rtm_iceberg",
        use_pipe_sql=False,
    )
)
