import os
import json
import time
import random
import logging
from datetime import datetime, timezone

logging.basicConfig(level=logging.INFO, format="%(asctime)s [%(levelname)s] %(message)s")
logger = logging.getLogger("iot-simulator")

PROJECT_ID = os.getenv("GCP_PROJECT_ID")
TOPIC_ID = os.getenv("PUBSUB_TOPIC")
INTERVAL_SECONDS = int(os.getenv("INTERVAL_SECONDS", "60"))  # ค่าเริ่มต้นทุก 1 นาที

SENSORS = [
    {"device_id": "sensor-rack-01", "location": "Server Room A - Rack 1"},
    {"device_id": "sensor-rack-02", "location": "Server Room A - Rack 2"},
    {"device_id": "sensor-ac-204", "location": "Office Room 204"},
]


def generate_sensor_event():
    sensor = random.choice(SENSORS)
    temp_c = round(random.uniform(22.0, 38.0), 1)
    is_alert = temp_c >= 32.0

    return {
        "source": "iot-simulator",
        "device_id": sensor["device_id"],
        "location": sensor["location"],
        "temperature_c": temp_c,
        "severity": "CRITICAL" if is_alert else "INFO",
        "message": (
            f"High temp alert! {sensor['location']} reached {temp_c}°C"
            if is_alert
            else f"Normal reading at {sensor['location']}: {temp_c}°C"
        ),
        "timestamp": datetime.now(timezone.utc).isoformat(),
    }


def publish_event(event: dict):
    payload = json.dumps(event, ensure_ascii=False).encode("utf-8")

    if PROJECT_ID and TOPIC_ID:
        try:
            from google.cloud import pubsub_v1
            publisher = pubsub_v1.PublisherClient()
            topic_path = publisher.topic_path(PROJECT_ID, TOPIC_ID)
            future = publisher.publish(topic_path, payload)
            msg_id = future.result(timeout=10)
            logger.info(f"[Pub/Sub] Sent ({event['severity']}) msg_id={msg_id}: {event['message']}")
        except Exception as e:
            logger.error(f"[Pub/Sub] Failed to publish: {e}")
    else:
        # โหมดจำลองบนเครื่อง Local (ยังไม่ได้ตั้งค่า GCP_PROJECT_ID / PUBSUB_TOPIC)
        logger.info(f"[Local Sim] ({event['severity']}) {event['message']}")


if __name__ == "__main__":
    logger.info(f"Starting IoT Simulator (interval={INTERVAL_SECONDS}s)...")
    try:
        while True:
            event = generate_sensor_event()
            publish_event(event)
            time.sleep(INTERVAL_SECONDS)
    except KeyboardInterrupt:
        logger.info("IoT Simulator stopped.")