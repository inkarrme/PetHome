
import os
import json
import uuid
from datetime import datetime, timezone
from kafka import KafkaProducer, KafkaConsumer
from dotenv import load_dotenv

load_dotenv()

KAFKA_SERVER = os.getenv(
    "KAFKA_BOOTSTRAP_SERVERS",
    "localhost:9092"
)


def create_producer():
    return KafkaProducer(
        bootstrap_servers=KAFKA_SERVER,
        value_serializer=lambda v: json.dumps(
            v, ensure_ascii=False
        ).encode("utf-8"),
        acks="all",
        retries=5
    )


def publish_event(producer, topic, event_type, data):
    event = {
        "event_id": str(uuid.uuid4()),
        "event_type": event_type,
        "timestamp": datetime.now(timezone.utc).isoformat(),
        "data": data
    }

    producer.send(topic, value=event).get(timeout=10)

    print(f"[PRODUCER] {event_type} -> {topic}", flush=True)

    return event


def create_consumer(topics, group_id):
    return KafkaConsumer(
        *topics,
        bootstrap_servers=KAFKA_SERVER,
        group_id=group_id,
        auto_offset_reset="earliest",
        enable_auto_commit=False,
        value_deserializer=lambda v: json.loads(
            v.decode("utf-8")
        )
    )
