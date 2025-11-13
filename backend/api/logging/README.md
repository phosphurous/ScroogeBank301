Logging service
===============

This service consumes logging/transaction messages from an SQS queue, persists them into a Postgres table (`sqs_logs`), and exposes minimal HTTP endpoints to query communication status.

Configuration (env vars):

- SQS_QUEUE_URL (required) — full URL of the SQS queue to consume from
- AWS_REGION (optional) — AWS region, defaults to us-east-1
- AWS_ENDPOINT_URL (optional) — custom endpoint (useful for LocalStack)
- DB_URL (optional but recommended) — SQLAlchemy URL for Postgres e.g. `postgresql+psycopg2://user:pass@host:5432/db`
- LOG_LEVEL (optional) — python logging level (default INFO)
- PORT (optional) — API port (default 8080)

HTTP API:
- GET /health — basic health check
- GET /communications/{communicationId}/status — returns latest status for a communication
- GET /communications?clientId=...&limit=50 — list recent communications (filtered by client if provided)

Event contract (Feature 3):

Producers (clients-service, notification-service, transactions) should emit SQS messages like:

```
{
  "type": "client.created|client.updated|client.deleted|communication.sent|communication.failed|transaction.created|...",
  "source": "<service-name>",
  "clientId": "<optional>",
  "transactionId": "<optional>",
  "communicationId": "<optional>",
  "correlationId": "<optional shared id across related events>",
  "status": "SUCCESS|FAILURE|PENDING",
  "latencyMs": 123,
  "retries": 0,
  "ts": "2025-11-08T12:34:56Z"
}
```

DB schema:
Run `db/create_sqs_logs.sql` to provision the table and indices.

Build and run (docker):

1. Build image:
   docker build -t g4t2-logging:latest .

2. Run (example with LocalStack + Postgres):
   docker run --rm -p 8080:8080 \
     -e SQS_QUEUE_URL="http://localstack:4566/000000000000/events-queue" \
     -e AWS_ENDPOINT_URL=http://localstack:4566 -e AWS_REGION=us-east-1 \
     -e DB_URL="postgresql+psycopg2://user:pass@db:5432/app" \
     g4t2-logging:latest

Performance:
- SQS long-polling with batch size 10 for throughput.
- Insert via single-transaction batches (can be extended) and indexed queries for low-latency lookups.

Rollback strategy (optional):
- Use `correlationId` to implement idempotency and compensating actions at producers.
- Frequency: on every state-changing API call, emit an event; on failure events, downstream compensations can be triggered (out of scope for this service).
