#!/usr/bin/env python3
"""
Test script for MQ publishing using local test environment
"""
import os
import sys
from pathlib import Path

# Set test environment before importing config
os.environ["DOTENV_PATH"] = str(Path(__file__).parent / "config" / ".env.test")

# Now import and test
sys.path.append(str(Path(__file__).parent / "src"))
from tests.test_mq_connection import *
from tests.test_rabbitmq_publish import *

if __name__ == "__main__":
    print("Testing MQ connection and publishing with local configuration...")