import os
import boto3
import logging
import json
import time
from sqlalchemy import create_engine, text

# --- CONFIGURATION (env-driven) ---
LOG_LEVEL = os.getenv("LOG_LEVEL", "INFO").upper()
AWS_REGION = os.getenv("AWS_REGION", "us-east-1")
AWS_ENDPOINT_URL = os.getenv("AWS_ENDPOINT_URL")  # e.g. http://localstack:4566

# Prefer full Queue URL if provided; else try name and look it up
SQS_QUEUE_URL = os.getenv("SQS_QUEUE_URL")
SQS_QUEUE_NAME = os.getenv("SQS_QUEUE_NAME")

# Optional DB (not required for basic logging)
DB_URL = os.getenv("DB_URL")

# --- LOGGING ---
logging.basicConfig(level=getattr(logging, LOG_LEVEL, logging.INFO), format="%(asctime)s [%(levelname)s] %(message)s")
logger = logging.getLogger(__name__)

# --- AWS & DB CLIENTS ---
def create_sqs_client():
    kwargs = {"region_name": AWS_REGION}
    # Allow LocalStack or custom endpoints
    if AWS_ENDPOINT_URL:
        kwargs["endpoint_url"] = AWS_ENDPOINT_URL
    return boto3.client("sqs", **kwargs)

sqs = create_sqs_client()

engine = create_engine(DB_URL) if DB_URL else None

def process_message(message_body):
    """Insert message data into database"""
    try:
        data = json.loads(message_body)
        if engine is not None:
            with engine.begin() as conn:
                conn.execute(
                    text(
                        """
                        INSERT INTO sqs_logs (message_id, data, received_at)
                        VALUES (:message_id, :data, NOW())
                        """
                    ),
                    {"message_id": data.get("id"), "data": json.dumps(data)},
                )
            logger.info(f"Logged message {data.get('id')} into database.")
        else:
            # If no DB configured, just log to stdout
            logger.info(f"Received message payload: {data}")
    except Exception as e:
        logger.error(f"Error logging message: {e}")


def resolve_queue_url():
    """Resolve the SQS Queue URL from env or by name via AWS API."""
    global SQS_QUEUE_URL
    if SQS_QUEUE_URL:
        return SQS_QUEUE_URL
    if SQS_QUEUE_NAME:
        try:
            resp = sqs.get_queue_url(QueueName=SQS_QUEUE_NAME)
            SQS_QUEUE_URL = resp["QueueUrl"]
            logger.info(f"Resolved SQS queue URL from name '{SQS_QUEUE_NAME}': {SQS_QUEUE_URL}")
            return SQS_QUEUE_URL
        except Exception as e:
            logger.error(f"Failed to resolve queue URL for name '{SQS_QUEUE_NAME}': {e}")
    raise RuntimeError("SQS queue not configured. Set SQS_QUEUE_URL or SQS_QUEUE_NAME in environment.")

def poll_sqs():
    """Continuously poll SQS for new messages"""
    queue_url = resolve_queue_url()
    logger.info(f"Using SQS queue URL: {queue_url} | region={AWS_REGION} endpoint={AWS_ENDPOINT_URL or 'default'}")
    while True:
        try:
            response = sqs.receive_message(
                QueueUrl=queue_url,
                MaxNumberOfMessages=10,
                WaitTimeSeconds=10
            )

            messages = response.get("Messages", [])
            if not messages:
                continue

            for msg in messages:
                logger.info(f"Received message: {msg['MessageId']}")
                process_message(msg["Body"])

                # Delete from SQS after successful processing
                sqs.delete_message(
                    QueueUrl=queue_url,
                    ReceiptHandle=msg["ReceiptHandle"]
                )
                logger.info(f"Deleted message {msg['MessageId']} from queue")

        except Exception as e:
            logger.error(f"Error polling SQS: {e}")
            time.sleep(5)

if __name__ == "__main__":
    logger.info("Starting SQS consumer service...")
    poll_sqs()
