
import threading
import time
from fastapi import FastAPI
from common.database import get_connection
from common.kafka_client import (
    create_producer,
    create_consumer,
    publish_event
)

app = FastAPI(title="PetHome - Pet Service")

producer = create_producer()


def process_event(event):
    event_type = event["event_type"]
    data = event["data"]

    if event_type == "ApplicationCreated":
        with get_connection("pet") as conn:
            pet = conn.execute(
                "SELECT * FROM pets WHERE id = %s FOR UPDATE",
                (data["pet_id"],)
            ).fetchone()

            if pet and (
                pet["status"] == "AVAILABLE"
                or (
                    pet["status"] == "RESERVED"
                    and str(pet["application_id"])
                    == data["application_id"]
                )
            ):
                conn.execute(
                    """
                    UPDATE pets
                    SET status = 'RESERVED',
                        application_id = %s
                    WHERE id = %s
                    """,
                    (data["application_id"], data["pet_id"])
                )

                result = "PetReserved"
                data["pet_name"] = pet["name"]

            else:
                result = "PetUnavailable"
                data["reason"] = "Pet is not available"

        publish_event(producer, "pets", result, data)

    elif event_type == "AdoptionApproved":
        with get_connection("pet") as conn:
            conn.execute(
                """
                UPDATE pets SET status = 'ADOPTED'
                WHERE id = %s AND application_id = %s
                AND status = 'RESERVED'
                """,
                (data["pet_id"], data["application_id"])
            )

    elif event_type == "AdoptionRejected":
        with get_connection("pet") as conn:
            conn.execute(
                """
                UPDATE pets
                SET status = 'AVAILABLE',
                    application_id = NULL
                WHERE id = %s AND application_id = %s
                AND status = 'RESERVED'
                """,
                (data["pet_id"], data["application_id"])
            )


def consume_events():
    while True:
        consumer = None
        try:
            consumer = create_consumer(
                ["applications", "adoptions"],
                "pet-service-group"
            )

            print("[PET SERVICE] Consumer started", flush=True)

            for message in consumer:
                event = message.value

                print(
                    "[CONSUMER]", event["event_type"],
                    flush=True
                )

                process_event(event)
                consumer.commit()

        except Exception as error:
            print("[ERROR]", error, flush=True)
            time.sleep(3)

        finally:
            if consumer is not None:
                consumer.close()


@app.on_event("startup")
def startup():
    threading.Thread(
        target=consume_events,
        daemon=True
    ).start()


@app.get("/")
def home():
    return {
        "service": "Pet Service",
        "status": "running"
    }


@app.get("/pets")
def get_pets():
    with get_connection("pet") as conn:
        return conn.execute(
            "SELECT * FROM pets ORDER BY id"
        ).fetchall()
