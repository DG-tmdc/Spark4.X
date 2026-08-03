import argparse
import os
import time

from pyspark.sql import SparkSession


def split_sql_statements(text: str) -> list[str]:
    statements: list[str] = []
    buffer: list[str] = []
    in_single = False
    in_double = False

    for raw_line in text.splitlines():
        line = raw_line.strip()
        if not line or line.startswith("--"):
            continue
        buffer.append(raw_line)
        in_single = in_single ^ (raw_line.count("'") % 2 == 1)
        in_double = in_double ^ (raw_line.count('"') % 2 == 1)
        if line.endswith(";") and not in_single and not in_double:
            statement = "\n".join(buffer).strip()
            if statement.endswith(";"):
                statement = statement[:-1]
            if statement:
                statements.append(statement.strip())
            buffer = []

    tail = "\n".join(buffer).strip()
    if tail:
        if tail.endswith(";"):
            tail = tail[:-1]
        if tail:
            statements.append(tail.strip())

    return statements


def main() -> int:
    parser = argparse.ArgumentParser()
    parser.add_argument("--sql-file", required=True)
    parser.add_argument("--app-name", required=True)
    args = parser.parse_args()

    spark = (
        SparkSession.builder.appName(args.app_name)
        .config("spark.sql.shuffle.partitions", os.environ.get("SPARK_SHUFFLE_PARTITIONS", "4"))
        .config("spark.ui.showConsoleProgress", "true")
        .getOrCreate()
    )

    spark.sparkContext.setLogLevel(os.environ.get("SPARK_LOG_LEVEL", "WARN"))

    with open(args.sql_file, "r", encoding="utf-8") as handle:
        statements = split_sql_statements(handle.read())

    if not statements:
        raise RuntimeError(f"No SQL statements found in {args.sql_file}")

    print(f"Running {len(statements)} SQL statements from {args.sql_file}")

    for idx, statement in enumerate(statements, start=1):
        print(f"--- statement {idx}/{len(statements)} ---")
        print(statement)
        spark.sql(statement)

    active = spark.streams.active
    if active:
        print(f"Active streaming queries: {len(active)}")
        spark.streams.awaitAnyTermination()
    else:
        print("No active streaming queries detected. Keeping the driver alive for inspection.")
        while True:
            time.sleep(60)

    return 0


if __name__ == "__main__":
    raise SystemExit(main())
