import os
import boto3
import logging
import json
import time
from sqlalchemy import create_engine, text

# --- CONFIGURATION ---
AWS_REGION = "ap-southeast-1"
SQS_QUEUE_URL = "https://sqs.ap-southeast-1.amazonaws.com/123456789012/my-queue"
DB_URL = "postgresql://user:password@host:5432/mydb"

# --- LOGGING ---
logging.basicConfig(level=logging.INFO, format="%(asctime)s [%(levelname)s] %(message)s")

# --- AWS & DB CLIENTS ---
sqs = boto3.client("sqs", region_name=AWS_REGION)
engine = create_engine(DB_URL)

def process_message(message_body: str, sqs_message_id: str | None = None):
    """Persist the message. Prefer the SQS MessageId if payload lacks an id.

    Args:
        message_body: The SQS message body string.
        sqs_message_id: The SQS-assigned MessageId to use as a stable key when payload has no id.
    """
    try:
        data = json.loads(message_body)
        with engine.begin() as conn:
            conn.execute(
                text("""
                    INSERT INTO sqs_logs (message_id, data, received_at)
                    VALUES (:message_id, :data, NOW())
                """),
                {"message_id": data.get("id"), "data": json.dumps(data)},
            )
        logging.info(f"✅ Logged message {data.get('id')} into database.")
    except Exception as e:
        logging.error(f"❌ Error logging message: {e}")

def poll_sqs():
    """Continuously poll SQS for new messages"""
    while True:
        try:
            response = sqs.receive_message(
                QueueUrl=SQS_QUEUE_URL,
                MaxNumberOfMessages=10,
                WaitTimeSeconds=10
            )

            messages = response.get("Messages", [])
            if not messages:
                continue

            for msg in messages:
                logging.info(f"Received message: {msg['MessageId']}")
                process_message(msg["Body"])

                # Delete from SQS after successful processing
                sqs.delete_message(
                    QueueUrl=SQS_QUEUE_URL,
                    ReceiptHandle=msg["ReceiptHandle"]
                )
                logging.info(f"Deleted message {msg['MessageId']} from queue")

        except Exception as e:
            logging.error(f"Error polling SQS: {e}")
            time.sleep(5)

if __name__ == "__main__":
    logging.info("🚀 Starting SQS consumer service...")
    poll_sqs()
