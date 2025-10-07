#!/usr/bin/env python3
"""
Simple test script for RabbitMQ connection and publishing
"""
import json
import pika
from pathlib import Path

# Configuration for localhost testing
RABBITMQ_URL = "amqp://guest:guest@localhost:5672/"
RABBITMQ_QUEUE = "notifications"

def test_connection():
    """Test basic connection to RabbitMQ"""
    print("Testing RabbitMQ connection...")
    try:
        params = pika.URLParameters(RABBITMQ_URL)
        connection = pika.BlockingConnection(params)
        print(f"✅ Connected to RabbitMQ successfully at {RABBITMQ_URL}!")
        connection.close()
        return True
    except pika.exceptions.AMQPConnectionError as e:
        print(f"❌ Could not connect to RabbitMQ at {RABBITMQ_URL}: {e}")
        return False
    except Exception as e:
        print(f"❌ Unexpected error connecting to RabbitMQ: {e}")
        return False

def test_publish():
    """Test publishing a message to RabbitMQ"""
    print(f"\nTesting message publishing to queue '{RABBITMQ_QUEUE}'...")
    
    # Load sample message
    sample_file = Path(__file__).parent / "sample_message.json"
    try:
        with open(sample_file, 'r') as f:
            message = json.load(f)
    except FileNotFoundError:
        print(f"❌ Sample message file not found: {sample_file}")
        return False
    except json.JSONDecodeError as e:
        print(f"❌ Invalid JSON in sample message: {e}")
        return False

    # Connect and publish
    try:
        params = pika.URLParameters(RABBITMQ_URL)
        with pika.BlockingConnection(params) as connection:
            channel = connection.channel()
            
            # Declare the queue (durable)
            channel.queue_declare(queue=RABBITMQ_QUEUE, durable=True)
            
            # Publish the message
            channel.basic_publish(
                exchange="",
                routing_key=RABBITMQ_QUEUE,
                body=json.dumps(message).encode("utf-8"),
                properties=pika.BasicProperties(
                    delivery_mode=2,  # make message persistent
                ),
            )
            print("✅ Message published successfully!")
            return True
            
    except pika.exceptions.AMQPConnectionError as e:
        print(f"❌ Could not connect to RabbitMQ: {e}")
        return False
    except Exception as e:
        print(f"❌ Unexpected error during publishing: {e}")
        return False

if __name__ == "__main__":
    print("=== RabbitMQ Testing ===")
    
    # Test connection first
    if test_connection():
        # If connection works, test publishing
        test_publish()
    else:
        print("\n💡 Troubleshooting tips:")
        print("1. Make sure RabbitMQ is running: docker-compose up rabbitmq -d")
        print("2. Check if the container is healthy: docker ps --filter name=rabbitmq")
        print("3. Visit management UI: http://localhost:15672 (guest/guest)")