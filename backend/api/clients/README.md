client-service

This Spring Boot service manages clients and now emits events and emails when a client is created.

What happens on create:
- Persists the new client in Postgres
- Publishes a JSON event to SQS (consumed by the logging service)
- Sends a welcome email via SES

Environment variables (Docker compose sets these for LocalStack):
- SQS_QUEUE_URL: http://localstack:4566/000000000000/transaction-queue
- AWS_REGION: ap-southeast-1
- AWS_ACCESS_KEY_ID / AWS_SECRET_ACCESS_KEY: test
- AWS_ENDPOINT: http://localstack:4566
- SES_SENDER_EMAIL: Sender email
- SES_TO_EMAIL: Default recipient if client has no email

Optional properties (application.properties) exist for local runs without Docker. Env vars override properties.