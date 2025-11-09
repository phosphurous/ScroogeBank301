from types import SimpleNamespace
from fastapi.testclient import TestClient
from unittest.mock import Mock, patch
import sys
import os

sys.path.append(os.path.join(os.path.dirname(__file__), "..", "."))
import main

def make_response(text="", function_call=None):
    part = SimpleNamespace(text=text, function_call=function_call)
    content = SimpleNamespace(parts=[part])
    candidate = SimpleNamespace(content=content)
    return SimpleNamespace(candidates=[candidate], text=text)

client = TestClient(main.app)


def test_chat_no_function_call():
    # Model returns no function call, response.text should be returned
    resp = make_response(text="No function", function_call=None)
    main.client.models.generate_content = Mock(return_value=resp)

    r = client.post("/api/chatbot/chat", json={"message": "hello"})
    assert r.status_code == 200
    assert r.json() == {"response": "No function"}


def test_chat_generate_draft_function_call():
    # First call: model asks to call generate_draft
    fc = SimpleNamespace(name="generate_draft", args={"message": "Hello!"})
    first = make_response(text="", function_call=fc)
    # Second call: final model reply
    second = SimpleNamespace(candidates=[], text="Final reply")

    main.client.models.generate_content = Mock(side_effect=[first, second])

    # Ensure types.Part.from_function_response and types.Content exist and behave minimally
    main.types.Part.from_function_response = Mock(return_value=SimpleNamespace(from_function=True))
    main.types.Content = lambda **kwargs: SimpleNamespace(**kwargs)

    r = client.post("/api/chatbot/chat", json={"message": "please draft"})
    assert r.status_code == 200
    assert r.json() == {"response": "Final reply"}


def test_chat_get_all_clients_function_call():
    # First call: model requests get_all_clients with args
    fc = SimpleNamespace(name="get_all_clients", args={"page": "1", "size": "2", "q": "john"})
    first = make_response(text="", function_call=fc)
    # Second call: final model reply after function execution
    second = SimpleNamespace(candidates=[], text="Clients returned")

    main.client.models.generate_content = Mock(side_effect=[first, second])

    main.types.Part.from_function_response = Mock(return_value=SimpleNamespace(from_function=True))
    main.types.Content = lambda **kwargs: SimpleNamespace(**kwargs)

    # Patch requests.get used by FUNCTION_MAP to avoid real HTTP calls
    with patch.object(main, "requests") as mock_requests:
        mock_requests.get.return_value = Mock(json=Mock(return_value={"clients": [{"id": 1}]}))

        r = client.post("/api/chatbot/chat", json={"message": "list clients"})
        assert r.status_code == 200
        assert r.json() == {"response": "Clients returned"}
        mock_requests.get.assert_called()