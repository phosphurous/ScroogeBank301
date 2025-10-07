#!/usr/bin/env python3
"""
Quick diagnostic script for MQ setup
"""
import sys
import os
from pathlib import Path

print("=== MQ Setup Diagnostics ===")

# Check if RabbitMQ is running locally
print("\n1. Checking local RabbitMQ connection...")
try:
    import pika
    params = pika.ConnectionParameters('localhost', 5672, '/', pika.PlainCredentials('guest', 'guest'))
    connection = pika.BlockingConnection(params)
    print("✅ Local RabbitMQ (localhost:5672) is accessible")
    connection.close()
except Exception as e:
    print(f"❌ Local RabbitMQ not accessible: {e}")

# Check Docker containers
print("\n2. Checking Docker containers...")
os.system("docker ps --filter name=rabbitmq --format 'table {{.Names}}\t{{.Status}}\t{{.Ports}}'")

# Check configuration
print("\n3. Checking configuration...")
try:
    sys.path.append(str(Path(__file__).parent / "src"))
    from src.config import cfg
    print(f"RABBITMQ_URL: {cfg.rabbitmq_url}")
    print(f"RABBITMQ_QUEUE: {cfg.rabbitmq_queue}")
except Exception as e:
    print(f"❌ Config error: {e}")

print("\n4. Suggested next steps:")
print("- If local RabbitMQ works: Update .env to use localhost:5672")
print("- If Docker containers not running: Run 'docker-compose up rabbitmq -d'")
print("- Check RabbitMQ management UI at http://localhost:15672 (guest/guest)")