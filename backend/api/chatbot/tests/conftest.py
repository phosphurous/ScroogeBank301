import pytest
import sys
import os
from unittest.mock import Mock

sys.path.append(os.path.join(os.path.dirname(__file__), "..", "."))
import main

@pytest.fixture(autouse=True)
def mock_auth():
    # Mock auth for all tests
    main.verify_token = Mock(return_value={"username": "test"})
