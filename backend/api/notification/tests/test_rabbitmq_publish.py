import json
import pika
from src.config import cfg
from pathlib import Path

sample = Path(__file__).parent / "sample_message.json"
message = json.loads(sample.read_text())

print(f"Publishing test message to queue '{cfg.rabbitmq_queue}'...")

params = pika.URLParameters(cfg.rabbitmq_url)
connection = pika.BlockingConnection(params)
channel = connection.channel()
channel.queue_declare(queue=cfg.rabbitmq_queue, durable=True)

channel.basic_publish(
    exchange="",
    routing_key=cfg.rabbitmq_queue,
    body=json.dumps(message).encode("utf-8"),
    properties=pika.BasicProperties(
        delivery_mode=2,  # make message persistent
    ),
)

print("✅ Message published")
connection.close()
