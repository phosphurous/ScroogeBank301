from locust import HttpUser, task

class HealthEndpoint(HttpUser):
    @task
    def get_health(self):
        self.client.get("/api/users/health")
        self.client.get("/api/client/health")
        self.client.get("/api/transactions/health")
        self.client.get("/api/chatbot/health")