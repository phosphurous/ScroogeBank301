from locust import HttpUser, task, between
import random
import datetime
import uuid
from gevent.lock import Semaphore

# ---------------------------
#  SHARED STATE (ALL USERS)
# ---------------------------

shared_client_ids = []
shared_client_ids_lock = Semaphore()


class ClientUser(HttpUser):
    wait_time = between(1, 3)

    def on_start(self):
        # Auth setup for this simulated user
        self.token = "abc"
        self.headers = {"Authorization": f"Bearer {self.token}"}

    # ---------------------------
    #       READ OPERATIONS
    # ---------------------------

    @task(1)
    def get_health(self):
        self.client.get("/api/client/health", headers=self.headers)

    @task(6)
    def list_clients(self):
        self.client.get(
            "/api/client/clients",
            params={"page": 0, "size": 10},
            headers=self.headers,
        )

    @task(2)
    def get_client(self):
        # Prefer an existing client from the shared pool
        with shared_client_ids_lock:
            if shared_client_ids:
                client_id = random.choice(shared_client_ids)
            else:
                # fallback: random ID (may 404 if DB empty)
                client_id = f"C{random.randint(1,50):03d}"

        self.client.get(f"/api/client/clients/{client_id}", headers=self.headers)

    # @task(2)
    # def get_client_accounts(self):
    #     with shared_client_ids_lock:
    #         if shared_client_ids:
    #             client_id = random.choice(shared_client_ids)
    #         else:
    #             client_id = f"C{random.randint(1,50):03d}"

    #     self.client.get(
    #         f"/api/client/clients/{client_id}/accounts",
    #         params={"page": 0, "size": 5},
    #         headers=self.headers,
    #     )

    # ---------------------------
    #       WRITE OPERATIONS
    # ---------------------------

    @task(2)
    def create_client(self):
        # Generate a (practically) unique client ID
        client_id = "C" + uuid.uuid4().hex.upper()

        payload = {
            "clientId": client_id,
            "firstName": "Test",
            "lastName": "User",
            "dob": int(datetime.datetime(2000, 1, 1).timestamp() * 1000),
            "gender": "Male",
            "email": f"user{random.randint(1000,9999)}@test.com",
            "countryCode": "+65",
            "phoneNo": "12345678",
            "address": "123 Test Street",
            "city": "Singapore",
            "state": "Singapore",
            "country": "Singapore",
            "postalCode": "123456",
        }

        with self.client.post(
            "/api/client/clients",
            json=payload,
            catch_response=True,
            headers=self.headers,
        ) as resp:
            if resp.status_code == 201:
                # Only add to shared pool if creation succeeded
                with shared_client_ids_lock:
                    shared_client_ids.append(client_id)
                resp.success()
            else:
                resp.failure(f"POST /clients failed: {resp.text}")

    @task(2)
    def update_client(self):
        # Use an existing shared client; if none, skip
        with shared_client_ids_lock:
            if not shared_client_ids:
                return
            client_id = random.choice(shared_client_ids)

        payload = {
            "firstName": "Updated",
            "lastName": "User",
            "dob": int(datetime.datetime(2000, 1, 1).timestamp() * 1000),
            "gender": "Male",
            "email": f"updated{random.randint(1000,9999)}@test.com",
            "countryCode": "+65",
            "phoneNo": "98765432",
            "address": "456 Updated Road",
            "city": "Singapore",
            "state": "Singapore",
            "country": "Singapore",
            "postalCode": "654321",
        }

        with self.client.put(
            f"/api/client/clients/{client_id}",
            json=payload,
            catch_response=True,
            headers=self.headers,
        ) as resp:
            if resp.status_code in (200, 201):
                resp.success()
            else:
                resp.failure(f"PUT /clients/{client_id} failed: {resp.text}")

    @task(1)
    def delete_client(self):
        # Use an existing shared client; if none, skip
        with shared_client_ids_lock:
            if not shared_client_ids:
                return
            client_id = random.choice(shared_client_ids)

        with self.client.delete(
            f"/api/client/clients/{client_id}",
            catch_response=True,
            headers=self.headers,
        ) as resp:
            if resp.status_code == 200:
                # Remove from shared pool so others stop using it
                with shared_client_ids_lock:
                    try:
                        shared_client_ids.remove(client_id)
                    except ValueError:
                        # Another user might have already removed it
                        pass
                resp.success()
            else:
                resp.failure(f"DELETE /clients/{client_id} failed: {resp.text}")


    # @task(2)
    # def add_account(self):
    #     client_id = f"C{random.randint(1,50):03d}"

    #     payload = {
    #         "accountType": "Savings",
    #         "accountStatus": "Active",
    #         "openingDate": "2024-01-01",
    #         "initialDeposit": 100.0,
    #         "currency": "SGD",
    #         "branchId": "B001"
    #     }
    #     with self.client.post(f"/api/client/clients/{client_id}/accounts", json=payload, catch_response=True, headers=self.headers) as resp:
    #         if resp.status_code not in (200, 201):
    #             resp.failure(f"POST /clients/{client_id}/accounts failed: {resp.text}")
    #         else:
    #             resp.success()

    # @task(1)
    # def delete_account(self):
    #     account_id = f"A{random.randint(1,100):03d}"
    #     with self.client.delete(f"/api/client/accounts/{account_id}", catch_response=True, headers=self.headers) as resp:
    #         if resp.status_code != 200:
    #             resp.failure(f"DELETE /accounts/{account_id} failed: {resp.text}")
    #         else:
    #             resp.success()
    
     # ---------------------------
    #     VERIFY CLIENT TASK
    # ---------------------------

    # @task(1)
    # def verify_client(self):
    #     client_id = f"C{random.randint(1,50):03d}"
    #     with self.client.post(f"/api/client/clients/{client_id}/verify", catch_response=True, headers=self.headers) as resp:
    #         # Tests expect status 200 for both success & fail
    #         if resp.status_code != 200:
    #             resp.failure(f"POST /clients/{client_id}/verify failed: {resp.text}")
    #         else:
    #             resp.success()