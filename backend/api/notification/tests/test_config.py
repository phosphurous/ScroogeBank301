"""
Test configuration for local development - bypasses Docker hostname issues
"""
import os
from dataclasses import dataclass

@dataclass
class TestConfig:
    rabbitmq_url: str = os.getenv("RABBITMQ_URL", "amqp://guest:guest@localhost:5672/")
    rabbitmq_queue: str = os.getenv("RABBITMQ_QUEUE", "notifications")
    smtp_host: str = os.getenv("SMTP_HOST", "smtp.gmail.com")
    smtp_port: int = int(os.getenv("SMTP_PORT", 587))
    smtp_username: str = os.getenv("SMTP_USERNAME", "")
    smtp_password: str = os.getenv("SMTP_PASSWORD", "")
    email_from: str = os.getenv("EMAIL_FROM", "no-reply@example.com")
    email_subject_prefix: str = os.getenv("EMAIL_SUBJECT_PREFIX", "[Notif]")
    max_reconnect_tries: int = int(os.getenv("MAX_RECONNECT_TRIES", 10))

test_cfg = TestConfig()