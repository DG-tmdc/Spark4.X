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

# Put the Iceberg and JDBC jars directly on Spark's classpath so the
# pipeline runner can resolve the catalog classes during session creation.
COPY deps/iceberg-jars/*.jar /opt/spark/jars/

RUN python3 -m pip install --no-cache-dir \
    "pandas>=2.2.0" \
    "pyarrow>=15.0.0" \
    "grpcio>=1.76.0" \
    "grpcio-status>=1.76.0" \
    "googleapis-common-protos>=1.71.0" \
    "zstandard>=0.25.0" \
    "PyYAML>=6.0.2"

ENV SPARK_HOME=/opt/spark \
    PATH=/opt/spark/bin:/usr/local/bin:/usr/bin:/bin \
    PYSPARK_PYTHON=/usr/local/bin/python3 \
    PYSPARK_DRIVER_PYTHON=/usr/local/bin/python3 \
    PYTHONUNBUFFERED=1

WORKDIR /workspace

ENTRYPOINT ["/usr/bin/tini", "--"]
