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

# Allow constructing DB_URL from components (useful when Terraform provides endpoint/user separately)
DB_URL = os.getenv("DB_URL")
DB_HOST = os.getenv("DB_HOST")
DB_PORT = os.getenv("DB_PORT", "5432")
DB_NAME = os.getenv("DB_NAME", "logging")
DB_USER = os.getenv("DB_USER")
DB_PASSWORD = os.getenv("DB_PASSWORD")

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

def build_db_url():
    if DB_URL and DB_URL.strip():
        return DB_URL
    if DB_HOST and DB_USER and DB_PASSWORD:
        return f"postgresql://{DB_USER}:{DB_PASSWORD}@{DB_HOST}:{DB_PORT}/{DB_NAME}"
    return None


_db_url = build_db_url()
engine = create_engine(_db_url) if _db_url else None

def wait_for_db(retries: int = 6, delay_sec: int = 5):
    """Wait for DB to be connectable, with retries."""
    global engine
    if engine is None:
        return
    attempt = 0
    while attempt < retries:
        try:
            with engine.connect() as conn:
                conn.execute(text("SELECT 1"))
            logger.info("Successfully connected to the database")
            return
        except Exception as e:
            attempt += 1
            logger.warning(f"Database not ready (attempt {attempt}/{retries}): {e}")
            time.sleep(delay_sec)
    logger.error("Could not connect to database after retries")

def ensure_tables():
    """Create necessary tables if they do not exist: sqs_logs and logs."""
    if engine is None:
        return
    with engine.begin() as conn:
        # Generic SQS logs table (used by existing code)
        conn.execute(
            text(
                """
                CREATE TABLE IF NOT EXISTS sqs_logs (
                  id SERIAL PRIMARY KEY,
                  message_id VARCHAR(255),
                  correlation_id VARCHAR(255),
                  event_type VARCHAR(255),
                  event_category VARCHAR(100),
                  source_service VARCHAR(255),
                  client_id VARCHAR(255),
                  transaction_id VARCHAR(255),
                  communication_id VARCHAR(255),
                  status VARCHAR(50),
                  latency_ms INTEGER,
                  retries INTEGER,
                  data JSONB,
                  received_at TIMESTAMP
                )
                """
            )
        )
        # Structured CRUD logs table - schema per attachment
        conn.execute(
            text(
                """
                CREATE TABLE IF NOT EXISTS logs (
                  id SERIAL PRIMARY KEY,
                  crud_operation VARCHAR(50),
                  attribute_name VARCHAR(255),
                  before_value TEXT,
                  after_value TEXT,
                  agent_id VARCHAR(255),
                  client_id VARCHAR(255),
                  datetime TIMESTAMP
                )
                """
            )
    )


def create_structured_log(crud_operation: str, attribute_name: str, before_value: Optional[str], after_value: Optional[str], agent_id: Optional[str], client_id: Optional[str], ts: Optional[datetime], message_id: Optional[str] = None):
    """Insert a structured CRUD log row into the `logs` table.

    Parameters mirror the required schema. If `ts` is None, the DB's NOW() will be used.
    This function centralizes insertion and error handling for structured logs.
    """
    if engine is None:
        logger.warning("DB not configured; skipping structured log insert")
        return
    try:
        with engine.begin() as conn:
            if ts:
                conn.execute(
                    text(
                        """
                        INSERT INTO logs (crud_operation, attribute_name, before_value, after_value, agent_id, client_id, datetime)
                        VALUES (:crud_operation, :attribute_name, :before_value, :after_value, :agent_id, :client_id, :dt)
                        """
                    ),
                    {
                        "crud_operation": crud_operation,
                        "attribute_name": attribute_name,
                        "before_value": before_value,
                        "after_value": after_value,
                        "agent_id": agent_id,
                        "client_id": client_id,
                        "dt": ts,
                    },
                )
            else:
                conn.execute(
                    text(
                        """
                        INSERT INTO logs (crud_operation, attribute_name, before_value, after_value, agent_id, client_id, datetime)
                        VALUES (:crud_operation, :attribute_name, :before_value, :after_value, :agent_id, :client_id, NOW())
                        """
                    ),
                    {
                        "crud_operation": crud_operation,
                        "attribute_name": attribute_name,
                        "before_value": before_value,
                        "after_value": after_value,
                        "agent_id": agent_id,
                        "client_id": client_id,
                    },
                )
        logger.info(f"Inserted structured log ({crud_operation}) for client_id={client_id} message_id={message_id}")
    except Exception as e:
        logger.error(f"Failed to insert structured log: {e}")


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
        # If the message follows the CRUD logging schema (attachment), insert into the logs table
        if engine is not None:
            # If message is a CRUD log, prefer inserting into structured logs table
            if isinstance(data, dict) and data.get("crud_operation"):
                crud_op = data.get("crud_operation")
                attr = data.get("attribute_name")
                before = data.get("before_value")
                after = data.get("after_value")
                agent = data.get("agent_id")
                client = data.get("client_id")
                dt_raw = data.get("datetime")
                # parse ISO8601 datetime if provided
                ts = None
                if dt_raw:
                    try:
                        # datetime.fromisoformat supports offsets in Python 3.11+, handle common cases
                        ts = datetime.fromisoformat(dt_raw)
                    except Exception:
                        try:
                            # as fallback, strip Z and parse
                            ts = datetime.fromisoformat(dt_raw.replace("Z", "+00:00"))
                        except Exception:
                            ts = None

                # Use helper to create structured log entry so behavior is centralized
                # Always attempt to insert structured logs even if datetime is missing
                create_structured_log(crud_op, attr, before, after, agent, client, ts, message_id)
                return True

            # For non-CRUD messages, keep existing generic sqs_logs table insertion
            enriched = normalize_event(data)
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
                        # keep JSON as text but stored in JSONB column by the DB adapter
                        "data": json.dumps(data),
                    },
                )
            logger.info(f"Logged event {enriched['event_type']} (message {message_id})")
            return True
        else:
            enriched = normalize_event(data)
            logger.info(f"[NO-DB] Received event: {enriched['event_type']} raw={data}")
            return True
    except Exception as e:
        logger.error(f"Error logging message {message_id}: {e}")
        return False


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
                success = process_message(msg["Body"], msg["MessageId"])

                # Delete from SQS only after successful processing
                if success:
                    try:
                        sqs.delete_message(
                            QueueUrl=queue_url,
                            ReceiptHandle=msg["ReceiptHandle"]
                        )
                        logger.info(f"Deleted message {msg['MessageId']} from queue")
                    except Exception as e:
                        logger.error(f"Failed to delete message {msg['MessageId']}: {e}")
                else:
                    logger.error(f"Processing failed for message {msg['MessageId']}; leaving message in queue for retry")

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

# Note: run_consumer_and_api() below starts both the SQS consumer (background thread)
# and the FastAPI status API; avoid directly calling poll_sqs() here so startup is
# consistent when running the module as a service.

# ------------------------
# Minimal FastAPI for status
# ------------------------
app = FastAPI(title="Logging Status API", version="1.0.0")

@app.get("/api/logging/health")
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
    # Wait for DB (if configured) and ensure DB tables exist before starting
    try:
        wait_for_db()
    except Exception as e:
        logger.warning(f"Error while waiting for DB: {e}")

    try:
        ensure_tables()
    except Exception as e:
        logger.error(f"Error ensuring DB tables: {e}")

    # Start SQS consumer in a background thread
    t = threading.Thread(target=poll_sqs, daemon=True)
    t.start()
    # Run FastAPI app (blocking)
    uvicorn.run(app, host="0.0.0.0", port=int(os.getenv("PORT", "8080")))

if __name__ == "__main__":
    logger.info("Starting logging service (consumer + API)...")
    run_consumer_and_api()
