import base64
import json
import os
import logging
import requests
import functions_framework

logging.basicConfig(level=logging.INFO)
logger = logging.getLogger("discord-notifier")

DISCORD_WEBHOOK_URL = os.getenv("DISCORD_WEBHOOK_URL")


@functions_framework.cloud_event
def pubsub_to_discord(cloud_event):
    """รับข้อความจาก Pub/Sub แล้วส่งแจ้งเตือนเข้า Discord Webhook"""
    if not DISCORD_WEBHOOK_URL:
        logger.error("DISCORD_WEBHOOK_URL is not set!")
        return

    # ถอดรหัสข้อความจาก Pub/Sub (base64 -> string -> dict)
    pubsub_message = cloud_event.data.get("message", {})
    raw_data = pubsub_message.get("data", "")

    if not raw_data:
        logger.warning("Received empty Pub/Sub message.")
        return

    try:
        decoded_str = base64.b64decode(raw_data).decode("utf-8")
        payload = json.loads(decoded_str)
    except Exception as e:
        logger.error(f"Failed to decode message: {e}")
        return

    # แยกประเภทการแจ้งเตือน (IoT Simulator vs Ticket System)
    source = payload.get("source", "ticket-system")

    if source == "iot-simulator":
        severity = payload.get("severity", "INFO")
        color = 0xE74C3C if severity == "CRITICAL" else 0x2ECC71  # แดงถ้า Critical, เขียวถ้า Info
        title = f"IoT Alert ({severity})"
        description = payload.get("message", "No message")
        fields = [
            {"name": "Device", "value": str(payload.get("device_id", "-")), "inline": True},
            {"name": "Temperature", "value": f"{payload.get('temperature_c', '-')}°C", "inline": True},
        ]
    else:
        color = 0x3498DB  # สีฟ้าสำหรับ Ticket ใหม่
        title = f"New Ticket #{payload.get('ticket_id', '-')}"
        description = payload.get("title", payload.get("message", "New ticket created"))
        fields = [
            {"name": "Status", "value": str(payload.get("status", "OPEN")), "inline": True},
            {"name": "Reported By", "value": str(payload.get("created_by", "-")), "inline": True},
        ]

    discord_body = {
        "embeds": [
            {
                "title": title,
                "description": description,
                "color": color,
                "fields": fields,
            }
        ]
    }

    try:
        resp = requests.post(DISCORD_WEBHOOK_URL, json=discord_body, timeout=10)
        resp.raise_for_status()
        logger.info(f"Sent alert to Discord: {title}")
    except Exception as e:
        logger.error(f"Failed to send to Discord: {e}")