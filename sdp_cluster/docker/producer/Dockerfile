FROM redpandadata/redpanda:latest

USER root

RUN apt-get update \
  && mkdir -p /var/lib/apt/lists/partial \
  && apt-get install -y --no-install-recommends postgresql-client \
  && rm -rf /var/lib/apt/lists/*

