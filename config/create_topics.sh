#!/usr/bin/env bash
set -e

KAFKA_HOME="${KAFKA_HOME:-./kafka_2.13-4.0.0}"

for topic in applications pets adoptions; do
  "$KAFKA_HOME/bin/kafka-topics.sh" \
    --bootstrap-server localhost:9092 \
    --create \
    --if-not-exists \
    --topic "$topic" \
    --partitions 1 \
    --replication-factor 1
done
