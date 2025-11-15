from locust import HttpUser, task, between
import random
import datetime

class ClientUser(HttpUser):
    wait_time = between(1, 3)
    
    @task(1)
    def get_health(self):
        self.client.get("/api/client/health")

    @task(6)
    def list_clients(self):
        self.client.get("/api/client/clients", params={"page": 0, "size": 10})

    @task(2)
    def get_client(self):
        client_id = f"C{random.randint(1,50):03d}"  # IDs look like C001
        self.client.get(f"/api/client/clients/{client_id}")

    @task(2)
    def get_client_accounts(self):
        client_id = f"C{random.randint(1,50):03d}"  # IDs look like C001
        self.client.get(f"/api/client/clients/{client_id}/accounts", params={"page": 0, "size": 5})

    # ---------------------------
    #       WRITE OPERATIONS
    # ---------------------------

    @task(2)
    def create_client(self):
        payload = {
            "clientId": None,  # created by service
            "firstName": "Test",
            "lastName": "User",
            "dob": int(datetime.datetime(2000,1,1).timestamp() * 1000),
            "gender": "Male",
            "email": f"user{random.randint(1000,9999)}@test.com",
            "countryCode": "+65",
            "phoneNo": "12345678",
            "address": "123 Test Street",
            "city": "Singapore",
            "state": "Singapore",
            "country": "Singapore",
            "postalCode": "123456"
        }
        with self.client.post("/api/client/clients", json=payload, catch_response=True) as resp:
            if resp.status_code != 201:
                resp.failure(f"POST /clients failed: {resp.text}")
            else:
                resp.success()

    @task(2)
    def update_client(self):
        client_id = f"C{random.randint(1,50):03d}"
        payload = {
            "firstName": "Updated",
            "lastName": "User",
            "dob": int(datetime.datetime(2000,1,1).timestamp() * 1000),
            "gender": "Male",
            "email": f"updated{random.randint(1000,9999)}@test.com",
            "countryCode": "+65",
            "phoneNo": "98765432",
            "address": "456 Updated Road",
            "city": "Singapore",
            "state": "Singapore",
            "country": "Singapore",
            "postalCode": "654321"
        }
        with self.client.put(f"/api/client/clients/{client_id}", json=payload, catch_response=True) as resp:
            if resp.status_code not in (200, 201):
                resp.failure(f"PUT /clients/{client_id} failed: {resp.text}")
            else:
                resp.success()

    @task(1)
    def delete_client(self):
        client_id = f"C{random.randint(1,50):03d}"
        with self.client.delete(f"/api/client/clients/{client_id}", catch_response=True) as resp:
            if resp.status_code != 200:
                resp.failure(f"DELETE /clients/{client_id} failed: {resp.text}")
            else:
                resp.success()

    @task(2)
    def add_account(self):
        client_id = f"C{random.randint(1,50):03d}"

        payload = {
            "accountType": "Savings",
            "accountStatus": "Active",
            "openingDate": "2024-01-01",
            "initialDeposit": 100.0,
            "currency": "SGD",
            "branchId": "B001"
        }
        with self.client.post(f"/api/client/clients/{client_id}/accounts", json=payload, catch_response=True) as resp:
            if resp.status_code not in (200, 201):
                resp.failure(f"POST /clients/{client_id}/accounts failed: {resp.text}")
            else:
                resp.success()

    @task(1)
    def delete_account(self):
        account_id = f"A{random.randint(1,100):03d}"
        with self.client.delete(f"/api/client/accounts/{account_id}", catch_response=True) as resp:
            if resp.status_code != 200:
                resp.failure(f"DELETE /accounts/{account_id} failed: {resp.text}")
            else:
                resp.success()
    
     # ---------------------------
    #     VERIFY CLIENT TASK
    # ---------------------------

    @task(1)
    def verify_client(self):
        client_id = f"C{random.randint(1,50):03d}"
        with self.client.post(f"/api/client/clients/{client_id}/verify", catch_response=True) as resp:
            # Tests expect status 200 for both success & fail
            if resp.status_code != 200:
                resp.failure(f"POST /clients/{client_id}/verify failed: {resp.text}")
            else:
                resp.success()