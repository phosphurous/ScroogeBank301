import json
import pika
from .test_config import test_cfg
from pathlib import Path
import sys

# Load sample message
sample = Path(__file__).parent / "sample_message.json"
try:
    message = json.loads(sample.read_text())
except FileNotFoundError:
    print(f"❌ Sample message file not found: {sample}")
    sys.exit(1)
except json.JSONDecodeError as e:
    print(f"❌ Invalid JSON in sample message: {e}")
    sys.exit(1)

print(f"Publishing test message to queue '{test_cfg.rabbitmq_queue}'...")

# Connect to RabbitMQ
params = pika.URLParameters(test_cfg.rabbitmq_url)
try:
    with pika.BlockingConnection(params) as connection:
        channel = connection.channel()
        # Declare the queue (durable)
        channel.queue_declare(queue=test_cfg.rabbitmq_queue, durable=True)

        # Publish the message
        channel.basic_publish(
            exchange="",
            routing_key=test_cfg.rabbitmq_queue,
            body=json.dumps(message).encode("utf-8"),
            properties=pika.BasicProperties(
                delivery_mode=2,  # make message persistent
            ),
        )
        print("✅ Message published")
except pika.exceptions.AMQPConnectionError as e:
    print(f"❌ Could not connect to RabbitMQ: {e}")
except Exception as e:
    print(f"❌ Unexpected error: {e}")
