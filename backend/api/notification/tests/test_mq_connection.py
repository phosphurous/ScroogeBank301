import pika
from .test_config import test_cfg

# Use localhost configuration for testing
params = pika.URLParameters(test_cfg.rabbitmq_url)

try:
    connection = pika.BlockingConnection(params)
    print(f"✅ Connected to RabbitMQ successfully at {test_cfg.rabbitmq_url}!")
    connection.close()
except pika.exceptions.AMQPConnectionError as e:
    print(f"❌ Could not connect to RabbitMQ at {test_cfg.rabbitmq_url}:", e)
except Exception as e:
    print(f"❌ Unexpected error connecting to RabbitMQ: {e}")
