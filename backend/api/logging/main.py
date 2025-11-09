import os
import boto3
import logging
import json
import time
import uuid
from datetime import datetime
import threading
from typing import Optional

from fastapi import FastAPI, HTTPException
from fastapi.responses import JSONResponse
import uvicorn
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

def normalize_event(raw: dict) -> dict:
    """Normalize incoming event payload to enriched schema columns.

    Expected generic contract (producers SHOULD send these keys when possible):
    {
      "type": "client.created|client.updated|client.deleted|communication.sent|communication.failed|transaction.created|...",
      "source": "clients-service|notification-service|transaction-service|...",
      "clientId": "optional",
      "transactionId": "optional",
      "communicationId": "optional",
      "correlationId": "optional shared id across related events",
      "status": "SUCCESS|FAILURE|PENDING",
      "latencyMs": 123,
      "retries": 0,
      "ts": "ISO8601 timestamp"
    }
    """
    event_type = raw.get("type") or raw.get("eventType") or "unknown"
    source = raw.get("source") or raw.get("service") or "unknown"
    client_id = raw.get("clientId") or raw.get("client_id")
    tx_id = raw.get("transactionId") or raw.get("transaction_id")
    comm_id = raw.get("communicationId") or raw.get("communication_id")
    correlation_id = raw.get("correlationId") or raw.get("correlation_id") or tx_id or client_id
    status = raw.get("status") or ("FAILURE" if event_type.endswith("failed") else "SUCCESS")
    latency_ms = raw.get("latencyMs") or raw.get("latency_ms")
    retries = raw.get("retries") or 0

    # Derive high-level category
    if event_type.startswith("client."):
        category = "client"
    elif event_type.startswith("communication."):
        category = "communication"
    elif event_type.startswith("transaction."):
        category = "transaction"
    else:
        category = "other"

    return {
        "event_type": event_type,
        "event_category": category,
        "source_service": source,
        "client_id": client_id,
        "transaction_id": tx_id,
        "communication_id": comm_id,
        "correlation_id": correlation_id,
        "status": status,
        "latency_ms": latency_ms,
        "retries": retries,
    }

def process_message(message_body, message_id: str):
    """Insert message data into database with normalized columns"""
    try:
        data = json.loads(message_body)
        enriched = normalize_event(data)
        if engine is not None:
            with engine.begin() as conn:
                conn.execute(
                    text(
                        """
                        INSERT INTO sqs_logs (
                          message_id, correlation_id, event_type, event_category, source_service,
                          client_id, transaction_id, communication_id, status, latency_ms, retries,
                          data, received_at
                        ) VALUES (
                          :message_id, :correlation_id, :event_type, :event_category, :source_service,
                          :client_id, :transaction_id, :communication_id, :status, :latency_ms, :retries,
                          :data, NOW()
                        )
                        """
                    ),
                    {
                        "message_id": message_id,
                        "correlation_id": enriched["correlation_id"],
                        "event_type": enriched["event_type"],
                        "event_category": enriched["event_category"],
                        "source_service": enriched["source_service"],
                        "client_id": enriched["client_id"],
                        "transaction_id": enriched["transaction_id"],
                        "communication_id": enriched["communication_id"],
                        "status": enriched["status"],
                        "latency_ms": enriched["latency_ms"],
                        "retries": enriched["retries"],
                        "data": json.dumps(data),
                    },
                )
            logger.info(f"Logged event {enriched['event_type']} (message {message_id})")
        else:
            logger.info(f"[NO-DB] Received event: {enriched['event_type']} raw={data}")
    except Exception as e:
        logger.error(f"Error logging message {message_id}: {e}")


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
                process_message(msg["Body"], msg["MessageId"])

                # Delete from SQS after successful processing
                sqs.delete_message(
                    QueueUrl=queue_url,
                    ReceiptHandle=msg["ReceiptHandle"]
                )
                logger.info(f"Deleted message {msg['MessageId']} from queue")

        except Exception as e:
            logger.error(f"Error polling SQS: {e}")
            time.sleep(5)

def query_status_by_correlation(correlation_id: str):
    """Utility: fetch latest status for a correlation id (e.g. to serve an API later)."""
    if engine is None:
        return None
    with engine.begin() as conn:
        row = conn.execute(
            text(
                """
                SELECT event_type, status, received_at, data
                FROM sqs_logs
                WHERE correlation_id = :cid
                ORDER BY received_at DESC
                LIMIT 1
                """
            ),
            {"cid": correlation_id},
        ).fetchone()
    return dict(row) if row else None

if __name__ == "__main__":
    logger.info("Starting SQS consumer service with enriched logging...")
    poll_sqs()

# ------------------------
# Minimal FastAPI for status
# ------------------------
app = FastAPI(title="Logging Status API", version="1.0.0")

@app.get("/health")
def health():
    return {"ok": True}

@app.get("/communications/{communication_id}/status")
def get_comm_status(communication_id: str):
    if engine is None:
        raise HTTPException(status_code=503, detail="DB not configured")
    with engine.begin() as conn:
        row = conn.execute(
            text(
                """
                SELECT event_type, status, received_at, data
                FROM sqs_logs
                WHERE communication_id = :cid
                ORDER BY received_at DESC
                LIMIT 1
                """
            ),
            {"cid": communication_id},
        ).fetchone()
    if not row:
        raise HTTPException(status_code=404, detail="Communication not found")
    return {
        "communicationId": communication_id,
        "eventType": row.event_type,
        "status": row.status,
        "receivedAt": row.received_at.isoformat(),
        "data": row.data,
    }

@app.get("/communications")
def list_comms(clientId: Optional[str] = None, limit: int = 50):
    if engine is None:
        raise HTTPException(status_code=503, detail="DB not configured")
    where = ""
    params = {}
    if clientId:
        where = "WHERE client_id = :clientId"
        params["clientId"] = clientId
    # Proper boolean grouping to avoid precedence issues
    filter_sql = "WHERE (event_category = 'communication' OR event_type LIKE 'communication.%')"
    if clientId:
        filter_sql += " AND client_id = :clientId"
        params["clientId"] = clientId
    with engine.begin() as conn:
        rows = conn.execute(
            text(
                f"""
                SELECT communication_id, event_type, status, received_at
                FROM sqs_logs
                {filter_sql}
                ORDER BY received_at DESC
                LIMIT :limit
                """
            ),
            {**params, "limit": limit},
        ).fetchall()
    return [
        {
            "communicationId": r.communication_id,
            "eventType": r.event_type,
            "status": r.status,
            "receivedAt": r.received_at.isoformat(),
        }
        for r in rows
    ]


def run_consumer_and_api():
    # Start SQS consumer in a background thread
    t = threading.Thread(target=poll_sqs, daemon=True)
    t.start()
    # Run FastAPI app (blocking)
    uvicorn.run(app, host="0.0.0.0", port=int(os.getenv("PORT", "8080")))

if __name__ == "__main__":
    logger.info("Starting logging service (consumer + API)...")
    run_consumer_and_api()
