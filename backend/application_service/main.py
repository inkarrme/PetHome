
import uuid
from threading import Thread
from fastapi import FastAPI
from pydantic import BaseModel, Field

from common.database import get_connection
from common.kafka_client import (
    create_producer,
    create_consumer,
    publish_event
)

app = FastAPI(title="PetHome - Application Service")

producer = create_producer()


class ApplicationCreate(BaseModel):
    pet_id: int = Field(gt=0)
    applicant_name: str = Field(min_length=1, max_length=100)
    email: str = Field(min_length=3, max_length=150)
    age: int = Field(ge=0)
    has_home: bool


@app.get("/")
def home():
    return {
        "service": "Application Service",
        "status": "running"
    }


@app.get("/applications")
def get_applications():
    with get_connection("application") as conn:
        return conn.execute(
            "SELECT * FROM applications ORDER BY created_at DESC"
        ).fetchall()


@app.post("/applications", status_code=201)
def create_application(application: ApplicationCreate):
    application_id = str(uuid.uuid4())

    with get_connection("application") as conn:
        conn.execute(
            """
            INSERT INTO applications
            (id, pet_id, applicant_name, email,
             age, has_home, status)
            VALUES (%s, %s, %s, %s, %s, %s, 'PENDING')
            """,
            (
                application_id,
                application.pet_id,
                application.applicant_name,
                application.email,
                application.age,
                application.has_home
            )
        )

    data = application.model_dump()
    data["application_id"] = application_id

    publish_event(
        producer,
        "applications",
        "ApplicationCreated",
        data
    )

    return {
        "application_id": application_id,
        "status": "PENDING",
        "message": "Application submitted successfully"
    }


def process_event(event):
    event_type = event["event_type"]
    data = event["data"]

    if event_type == "AdoptionApproved":
        status = "APPROVED"

    elif event_type == "AdoptionRejected":
        status = "REJECTED"

    else:
        return

    with get_connection("application") as conn:
        result = conn.execute(
            """
            UPDATE applications
            SET status = %s
            WHERE id = %s
            """,
            (status, data["application_id"])
        )

        updated = result.rowcount

    print(
        f"[APPLICATION SERVICE] Received: {event_type}",
        flush=True
    )

    print(
        f"[APPLICATION SERVICE] Status: {status}, updated: {updated}",
        flush=True
    )


def consume_events():
    consumer = create_consumer(
        ["adoptions"],
        "application-service-group"
    )

    print("[APPLICATION SERVICE] Consumer started", flush=True)

    try:
        for message in consumer:
            process_event(message.value)
            consumer.commit()
    finally:
        consumer.close()


@app.on_event("startup")
def startup():
    Thread(target=consume_events, daemon=True).start()
