FROM python:3.13-slim-bookworm

ARG SPARK_VERSION=4.1.2
ARG HADOOP_PROFILE=hadoop3

ENV DEBIAN_FRONTEND=noninteractive

RUN apt-get update \
  && apt-get install -y --no-install-recommends \
    ca-certificates \
    curl \
    openjdk-17-jre-headless \
    tini \
  && rm -rf /var/lib/apt/lists/*

RUN curl -fL "https://archive.apache.org/dist/spark/spark-${SPARK_VERSION}/spark-${SPARK_VERSION}-bin-${HADOOP_PROFILE}.tgz" -o /tmp/spark.tgz \
  && tar -xzf /tmp/spark.tgz -C /opt \
  && mv "/opt/spark-${SPARK_VERSION}-bin-${HADOOP_PROFILE}" /opt/spark \
  && rm /tmp/spark.tgz

ENV SPARK_HOME=/opt/spark \
    PATH=/opt/spark/bin:/usr/local/bin:/usr/bin:/bin \
    PYSPARK_PYTHON=/usr/local/bin/python3 \
    PYSPARK_DRIVER_PYTHON=/usr/local/bin/python3 \
    PYTHONUNBUFFERED=1

WORKDIR /workspace

ENTRYPOINT ["/usr/bin/tini", "--"]
