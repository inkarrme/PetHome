from fastapi import FastAPI
from threading import Thread

from common.database import get_connection
from common.kafka_client import create_consumer

app = FastAPI(title="PetHome - Notification Service")


@app.get("/")
def home():
    return {
        "service": "Notification Service",
        "status": "running"
    }


@app.get("/notifications")
def get_notifications():
    with get_connection("notification") as conn:
        return conn.execute(
            "SELECT * FROM notifications ORDER BY id"
        ).fetchall()


def process_event(event):
    event_type = event["event_type"]
    data = event["data"]

    if event_type == "AdoptionApproved":
        message = (
            "Congratulations! Your adoption "
            "application has been approved."
        )

    elif event_type == "AdoptionRejected":
        message = (
            "Your adoption application was rejected. "
            f"Reason: {data['reason']}"
        )

    else:
        return

    with get_connection("notification") as conn:
        result = conn.execute(
            """
            INSERT INTO notifications
            (event_id, application_id, email, message)
            VALUES (%s, %s, %s, %s)
            ON CONFLICT (event_id) DO NOTHING
            RETURNING id
            """,
            (
                event["event_id"],
                data["application_id"],
                data["email"],
                message
            )
        ).fetchone()

    if result:
        print("[NOTIFICATION SERVICE] Notification created")
        print(f"Email: {data['email']}")
        print(f"Message: {message}")


def consume_events():
    consumer = create_consumer(
        ["adoptions"],
        "notification-service-group"
    )

    print("[NOTIFICATION SERVICE] Consumer started")

    for message in consumer:
        process_event(message.value)
        consumer.commit()


@app.on_event("startup")
def startup():
    Thread(target=consume_events, daemon=True).start()
