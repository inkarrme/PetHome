from fastapi import FastAPI
from threading import Thread

from common.database import get_connection
from common.kafka_client import (
    create_producer,
    create_consumer,
    publish_event
)

app = FastAPI(title="PetHome - Review Service")


@app.get("/")
def home():
    return {"service": "Review Service", "status": "running"}


@app.get("/reviews")
def get_reviews():
    with get_connection("review") as conn:
        return conn.execute(
            "SELECT * FROM reviews ORDER BY id"
        ).fetchall()


def process_event(event, producer):
    event_type = event["event_type"]
    data = event["data"]

    if event_type not in ["PetReserved", "PetUnavailable"]:
        return

    if event_type == "PetUnavailable":
        decision = "REJECTED"
        reason = "Pet is not available"

    elif data["age"] < 18:
        decision = "REJECTED"
        reason = "Applicant must be at least 18 years old"

    elif not data["has_home"]:
        decision = "REJECTED"
        reason = "Applicant must have a home"

    else:
        decision = "APPROVED"
        reason = "All requirements are satisfied"

    with get_connection("review") as conn:
        result = conn.execute(
            """
            INSERT INTO reviews
            (application_id, pet_id, decision, reason)
            VALUES (%s, %s, %s, %s)
            ON CONFLICT (application_id) DO NOTHING
            RETURNING id
            """,
            (
                data["application_id"],
                data["pet_id"],
                decision,
                reason
            )
        ).fetchone()

    if result is None:
        print("[REVIEW SERVICE] Duplicate application")
        return

    new_event = (
        "AdoptionApproved"
        if decision == "APPROVED"
        else "AdoptionRejected"
    )

    publish_event(
        producer,
        "adoptions",
        new_event,
        {
            **data,
            "decision": decision,
            "reason": reason
        }
    )

    print(f"[REVIEW SERVICE] Decision: {decision}")
    print(f"[REVIEW SERVICE] Reason: {reason}")


def consume_events():
    consumer = create_consumer(
        ["pets"], "review-service-group"
    )
    producer = create_producer()

    print("[REVIEW SERVICE] Consumer started")

    for message in consumer:
        process_event(message.value, producer)
        consumer.commit()


@app.on_event("startup")
def startup():
    Thread(target=consume_events, daemon=True).start()
