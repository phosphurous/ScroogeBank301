import os
import sys
import time
import json
import logging
import signal
import threading
from urllib.parse import urlparse
from typing import Any, Dict

from http.server import HTTPServer, BaseHTTPRequestHandler

import boto3
from botocore.config import Config
from botocore.exceptions import BotoCoreError, ClientError


LOG_LEVEL = os.getenv("LOG_LEVEL", "INFO")
logging.basicConfig(level=LOG_LEVEL, format="%(asctime)s [%(levelname)s] %(message)s")
logger = logging.getLogger("logging-service")


def make_sqs_client() -> Any:
    region = os.getenv("AWS_REGION", "us-east-1")
    endpoint = os.getenv("AWS_ENDPOINT_URL")  # for localstack/test

    config = Config(retries={"max_attempts": 3, "mode": "standard"})
    if endpoint:
        logger.info("Using custom SQS endpoint: %s", endpoint)
        return boto3.client("sqs", region_name=region, endpoint_url=endpoint, config=config)
    return boto3.client("sqs", region_name=region, config=config)


RUNNING = True
HEALTH_SERVER: HTTPServer | None = None
HEALTH_THREAD: threading.Thread | None = None


def handle_signal(signum, frame):
    global RUNNING
    logger.info("Received signal %s, shutting down...", signum)
    RUNNING = False


signal.signal(signal.SIGINT, handle_signal)
signal.signal(signal.SIGTERM, handle_signal)


def parse_sqs_message(body: str) -> Any:
    """Attempt to parse the SQS message body. Handles nested JSON (SNS -> SQS) gracefully."""
    try:
        parsed = json.loads(body)
    except json.JSONDecodeError:
        # Not JSON, return raw body
        return body

    # If SNS forwarded message, it may have a 'Message' field which is itself JSON
    if isinstance(parsed, dict) and "Message" in parsed:
        try:
            return json.loads(parsed["Message"])
        except Exception:
            return parsed["Message"]
    return parsed


def process_message(msg: Dict[str, Any]) -> bool:
    """Process a single SQS message. Return True if processed successfully and can be deleted."""
    body = msg.get("Body", "")
    parsed = parse_sqs_message(body)

    # Here we just log. In a real system we'd write to DB or forward to observability pipeline.
    logger.info("Received message id=%s, body=%s", msg.get("MessageId"), json.dumps(parsed, default=str))

    # TODO: add validation, schema checks, and retry logic as needed
    return True


def _is_truthy(val: str | None) -> bool:
    if val is None:
        return False
    return val.strip().lower() in {"1", "true", "yes", "y", "on"}


def extract_queue_name(queue_url: str) -> str:
    """Extract the SQS queue name from a queue URL.

    Works for LocalStack style URLs like:
    - http://localstack:4566/000000000000/my-queue
    - http://localhost:4566/queue/my-queue
    - https://sqs.us-east-1.amazonaws.com/123456789012/my-queue
    """
    parsed = urlparse(queue_url)
    parts = [p for p in parsed.path.split("/") if p]
    if not parts:
        return queue_url
    # last segment is the queue name in all common forms
    return parts[-1]


def ensure_queue_exists(client: Any, queue_url: str) -> str:
    """Ensure the queue referenced by queue_url exists; create it on LocalStack if missing.

    Controlled by env ALLOW_RUNTIME_QUEUE_CREATE (default true for local dev).
    Returns the canonical QueueUrl to use for API calls.
    """
    allow_create = _is_truthy(os.getenv("ALLOW_RUNTIME_QUEUE_CREATE", "true"))
    name = extract_queue_name(queue_url)

    try:
        resp = client.get_queue_url(QueueName=name)
        found_url = resp.get("QueueUrl")
        if found_url:
            logger.info("Using existing SQS queue '%s' at %s", name, found_url)
            return found_url
    except ClientError as e:
        code = e.response.get("Error", {}).get("Code")
        if code not in {"AWS.SimpleQueueService.NonExistentQueue", "QueueDoesNotExist"}:
            # Unexpected error; re-raise
            raise

    if not allow_create:
        logger.warning("Queue '%s' not found and ALLOW_RUNTIME_QUEUE_CREATE is disabled; continuing with provided URL", name)
        return queue_url

    # Attempt to create the queue (use FIFO attribute if name suggests it)
    attrs: Dict[str, str] = {}
    if name.endswith(".fifo"):
        attrs["FifoQueue"] = "true"
        attrs.setdefault("ContentBasedDeduplication", "true")

    logger.info("Creating SQS queue '%s' since it does not exist", name)
    create_resp = client.create_queue(QueueName=name, Attributes=attrs)
    created_url = create_resp.get("QueueUrl", queue_url)
    logger.info("Created SQS queue '%s' at %s", name, created_url)
    return created_url


class _HealthHandler(BaseHTTPRequestHandler):
    def log_message(self, format: str, *args) -> None:  # pragma: no cover - trivial
        # route HTTP server logs through the service logger
        logger.info("HTTP %s - %s", self.address_string(), format % args)

    def do_GET(self) -> None:
        if self.path != "/health":
            self.send_response(404)
            self.end_headers()
            return

        status = "ok" if RUNNING else "stopping"
        payload = {"status": status}
        b = json.dumps(payload).encode("utf-8")
        self.send_response(200)
        self.send_header("Content-Type", "application/json")
        self.send_header("Content-Length", str(len(b)))
        self.end_headers()
        self.wfile.write(b)


def start_health_server(port: int = 8081) -> None:
    """Start a simple HTTP health endpoint on a background thread.

    Uses only the standard library so we don't add new dependencies.
    """
    global HEALTH_SERVER, HEALTH_THREAD

    if HEALTH_SERVER is not None:
        return

    server = HTTPServer(("0.0.0.0", port), _HealthHandler)
    HEALTH_SERVER = server

    def _run() -> None:  # runs in background thread
        logger.info("Health server listening on 0.0.0.0:%d", port)
        try:
            server.serve_forever()
        except Exception:
            logger.exception("Health server error")

    t = threading.Thread(target=_run, name="health-server", daemon=True)
    HEALTH_THREAD = t
    t.start()


def stop_health_server(timeout: float = 5.0) -> None:
    global HEALTH_SERVER, HEALTH_THREAD
    if HEALTH_SERVER is None:
        return
    try:
        logger.info("Shutting down health server")
        HEALTH_SERVER.shutdown()
        HEALTH_THREAD and HEALTH_THREAD.join(timeout)
    except Exception:
        logger.exception("Error while shutting down health server")
    finally:
        HEALTH_SERVER = None
        HEALTH_THREAD = None


def main() -> None:
    queue_url = os.getenv("SQS_QUEUE_URL")
    if not queue_url:
        logger.error("Environment variable SQS_QUEUE_URL is required")
        sys.exit(2)

    client = make_sqs_client()

    wait_time = int(os.getenv("SQS_WAIT_TIME", "10"))
    max_messages = int(os.getenv("SQS_MAX_MESSAGES", "10"))
    visibility_timeout = int(os.getenv("SQS_VISIBILITY_TIMEOUT", "30"))
    poll_interval = float(os.getenv("POLL_INTERVAL", "1"))

    # Start the health endpoint
    try:
        health_port = int(os.getenv("HEALTH_PORT", "8081"))
    except Exception:
        health_port = 8081
    start_health_server(port=health_port)

    # Ensure the queue exists in LocalStack (or get canonical URL)
    try:
        queue_url = ensure_queue_exists(client, queue_url)
    except Exception:
        logger.exception("Failed to verify/create SQS queue. Will continue with provided URL: %s", queue_url)

    logger.info("Starting SQS consumer for %s", queue_url)
    try:
        while RUNNING:
            try:
                resp = client.receive_message(
                    QueueUrl=queue_url,
                    AttributeNames=["All"],
                    MessageAttributeNames=["All"],
                    MaxNumberOfMessages=max_messages,
                    WaitTimeSeconds=wait_time,
                    VisibilityTimeout=visibility_timeout,
                )

                messages = resp.get("Messages", [])
                if not messages:
                    # nothing received, small backoff
                    time.sleep(poll_interval)
                    continue

                for msg in messages:
                    receipt = msg.get("ReceiptHandle")
                    try:
                        ok = process_message(msg)
                        if ok and receipt:
                            # delete after successful processing
                            client.delete_message(QueueUrl=queue_url, ReceiptHandle=receipt)
                            logger.debug("Deleted message %s", msg.get("MessageId"))
                    except (BotoCoreError, ClientError) as e:
                        logger.exception("AWS error while processing message: %s", e)
                    except Exception:
                        logger.exception("Unexpected error when processing message")

            except (BotoCoreError, ClientError) as e:
                logger.exception("Error receiving messages: %s", e)
                time.sleep(5)
            except Exception:
                logger.exception("Unexpected consumer error")
                time.sleep(5)

    finally:
        # ensure resources are cleaned up
        logger.info("Consumer has stopped, cleaning up")
        try:
            stop_health_server()
        except Exception:
            logger.exception("Error stopping health server")


if __name__ == "__main__":
    main()
