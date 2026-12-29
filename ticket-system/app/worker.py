import logging
import os
import json
from concurrent.futures import ThreadPoolExecutor

logger = logging.getLogger("ticket-worker")
logging.basicConfig(level=logging.INFO)

# สร้าง ThreadPool สูงสุด 4 threads สำหรับงานแจ้งเตือน / I/O เบื้องหลัง
executor = ThreadPoolExecutor(max_workers=4)

def publish_ticket_event(ticket_data: dict):
    """
    ฟังก์ชันที่จะถูกเรียกใน Background Thread:
    - ถ้ามีค่า GCP_PROJECT_ID และ PUBSUB_TOPIC จะยิงเข้า Google Cloud Pub/Sub จริง
    - ถ้ายังไม่มี (ตอนเทสในเครื่อง) จะพิมพ์ Log จำลองการส่งแจ้งเตือนให้แทน
    """
    project_id = os.getenv("GCP_PROJECT_ID")
    topic_id = os.getenv("PUBSUB_TOPIC")

    payload = json.dumps(ticket_data, ensure_ascii=False).encode("utf-8")

    if project_id and topic_id:
        try:
            from google.cloud import pubsub_v1
            publisher = pubsub_v1.PublisherClient()
            topic_path = publisher.topic_path(project_id, topic_id)
            future = publisher.publish(topic_path, payload)
            message_id = future.result(timeout=10)
            logger.info(f"[Pub/Sub] Published ticket #{ticket_data.get('id')} -> msg_id={message_id}")
        except Exception as e:
            logger.error(f"[Pub/Sub] Failed to publish ticket #{ticket_data.get('id')}: {e}")
    else:
        # โหมดจำลองบนเครื่อง Local
        logger.info(f"[ThreadPool Worker] Simulated Alert Event for Ticket #{ticket_data.get('id')}: {ticket_data.get('title')}")

def enqueue_ticket_alert(ticket_data: dict):
    """ส่งงานเข้า ThreadPoolExecutor แบบ non-blocking"""
    executor.submit(publish_ticket_event, ticket_data)