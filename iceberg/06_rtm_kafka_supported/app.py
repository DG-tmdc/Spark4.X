from common.streaming_claim import Claim, run_claim

run_claim(
    Claim(
        name="rtm_kafka_supported",
        trigger="real_time",
        sink="kafka",
        output_mode="update",
        output_topic="claim-rtm-output",
        use_pipe_sql=False,
    )
)
