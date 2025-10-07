import json
import logging
import time
import pika
from .config import cfg
from .emailer import send_email

log = logging.getLogger(__name__)

def process_message(body: bytes):
    try:
        data = json.loads(body.decode("utf-8"))
    except Exception as e:
        log.exception("Invalid JSON: %s", e)
        return False

    # Validate minimal fields
    to_addr = data.get("to")
    subject = data.get("subject", "Notification")
    payload = data.get("payload", {})

    if not to_addr:
        log.error("Message missing 'to' field")
        return False

    # send email
    try:
        success = send_email(to_addr=to_addr, subject=subject, payload=payload, fail_silently=False)
        return success
    except Exception:
        log.exception("Error while sending email")
        return False

class RabbitConsumer:
    def __init__(self, url: str, queue: str):
        self.url = url
        self.queue = queue
        self.connection = None
        self.channel = None

    def connect(self):
        params = pika.URLParameters(self.url)
        self.connection = pika.BlockingConnection(params)
        self.channel = self.connection.channel()
        self.channel.queue_declare(queue=self.queue, durable=True)
        log.info("Connected to RabbitMQ and declared queue %s", self.queue)

    def start_consuming(self):
        tries = 0
        while True:
            try:
                if not self.connection or self.connection.is_closed:
                    log.info("Connecting to RabbitMQ...")
                    self.connect()
                for method_frame, properties, body in self.channel.consume(self.queue, inactivity_timeout=1):
                    if body:
                        log.info("Received message, processing...")
                        ok = process_message(body)
                        if ok:
                            self.channel.basic_ack(method_frame.delivery_tag)
                            log.info("Message acked")
                        else:
                            # On failure, we nack and requeue (or you can dead-letter)
                            self.channel.basic_nack(method_frame.delivery_tag, requeue=False)
                            log.info("Message nacked (not requeued)")
                    else:
                        # inactivity_timeout returned None; loop to check connection health
                        continue
            except pika.exceptions.AMQPConnectionError as e:
                tries += 1
                log.exception("AMQP connection error: %s", e)
                if cfg.max_reconnect_tries and tries > cfg.max_reconnect_tries:
                    log.error("Exceeded max reconnect tries (%s). Exiting.", cfg.max_reconnect_tries)
                    raise
                sleep = min(30, 2 ** tries)
                log.info("Reconnecting in %s seconds...", sleep)
                time.sleep(sleep)
            except Exception as e:
                log.exception("Unexpected error in consumer: %s", e)
                time.sleep(5)
