from locust import HttpUser, task, between
import random

class HealthUser(HttpUser):
    wait_time = between(1, 2)

    @task(2)
    def get_health(self):
        endpoints = [
            "/api/users/health",
            "/api/client/health",
            "/api/transactions/health",
            "/api/chatbot/health",
        ]
        for path in endpoints:
            with self.client.get(path, catch_response=True) as resp:
                if resp.status_code != 200:
                    resp.failure(f"{path} returned {resp.status_code}")
                else:
                    resp.success()

class ClientUser(HttpUser):
    wait_time = between(1, 3)

    @task(6)
    def list_clients(self):
        self.client.get("/api/client/clients", params={"page": 0, "size": 10})

    @task(2)
    def get_client(self):
        client_id = random.randint(1, 50)
        self.client.get(f"/api/client/clients/{client_id}")

    @task(2)
    def get_client_accounts(self):
        client_id = random.randint(1, 50)
        self.client.get(f"/api/client/clients/{client_id}/accounts", params={"page": 0, "size": 5})

    # ---------------------------
    #       WRITE OPERATIONS
    # ---------------------------

    @task(2)
    def create_client(self):
        payload = {
            "firstName": "Test",
            "lastName": "User",
            "email": f"user{random.randint(1000,9999)}@test.com",
            "phone": "555-1234"
        }
        with self.client.post("/api/client/clients", json=payload, catch_response=True) as resp:
            if resp.status_code != 201:
                resp.failure(f"POST /clients failed: {resp.text}")
            else:
                resp.success()

    @task(2)
    def update_client(self):
        client_id = random.randint(1, 50)
        payload = {
            "firstName": "Updated",
            "lastName": "User",
            "email": f"updated{random.randint(1000,9999)}@test.com",
            "phone": "555-9999"
        }
        with self.client.put(f"/api/client/clients/{client_id}", json=payload, catch_response=True) as resp:
            if resp.status_code not in (200, 201):
                resp.failure(f"PUT /clients/{client_id} failed: {resp.text}")
            else:
                resp.success()

    @task(1)
    def delete_client(self):
        client_id = random.randint(1, 50)
        with self.client.delete(f"/api/client/clients/{client_id}", catch_response=True) as resp:
            if resp.status_code != 200:
                resp.failure(f"DELETE /clients/{client_id} failed: {resp.text}")
            else:
                resp.success()

    @task(2)
    def add_account(self):
        client_id = random.randint(1, 50)
        payload = {
            "type": "CHECKING",
            "balance": 100.0
        }
        with self.client.post(f"/api/client/clients/{client_id}/accounts", json=payload, catch_response=True) as resp:
            if resp.status_code not in (200, 201):
                resp.failure(f"POST /clients/{client_id}/accounts failed: {resp.text}")
            else:
                resp.success()

    @task(1)
    def delete_account(self):
        account_id = random.randint(1, 100)
        with self.client.delete(f"/api/client/accounts/{account_id}", catch_response=True) as resp:
            if resp.status_code != 200:
                resp.failure(f"DELETE /accounts/{account_id} failed: {resp.text}")
            else:
                resp.success()

class TransactionUser(HttpUser):
    wait_time = between(1, 3)

    @task(5)
    def list_transactions(self):
        # adjust path /params if your transactions endpoint differs
        self.client.get("/api/transactions", params={"page": 0, "size": 10})


def random_message():
    samples = [
        "Hello, please summarize the last conversation.",
        "Draft a follow-up email about the meeting next week.",
        "What is the status of client 42?",
        "Create a short message asking the client to upload documents.",
        "Generate a polite reminder for an overdue payment."
    ]
    return random.choice(samples)

class ChatbotUser(HttpUser):
    wait_time = between(1, 4)

    @task(10)
    def chat_post(self):
        payload = {"message": random_message()}
        with self.client.post("/api/chatbot/chat", json=payload, catch_response=True) as resp:
            if resp.status_code != 200:
                resp.failure(f"/api/chatbot/chat returned {resp.status_code}")
                return
            try:
                data = resp.json()
            except Exception:
                resp.failure("response is not valid JSON")
                return
            if "response" not in data:
                resp.failure("missing 'response' field in chatbot reply")
            else:
                resp.success()