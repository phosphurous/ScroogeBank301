Logging service
===============

This service consumes logging/transaction messages from an SQS queue and writes them to stdout (or to your container's logs).

Configuration (env vars):

- SQS_QUEUE_URL (required) — full URL of the SQS queue to consume from
- AWS_REGION (optional) — AWS region, defaults to us-east-1
- AWS_ENDPOINT_URL (optional) — custom endpoint (useful for localstack)
- SQS_WAIT_TIME (optional) — long polling seconds (default 10)
- SQS_MAX_MESSAGES (optional) — max messages per receive (default 10)
- SQS_VISIBILITY_TIMEOUT (optional) — visibility timeout seconds (default 30)
- LOG_LEVEL (optional) — python logging level (default INFO)

Build and run (docker):

1. Build image:

   docker build -t g4t2-logging:latest .

2. Run (example with local AWS credentials):

   docker run --rm -e SQS_QUEUE_URL="https://sqs.us-east-1.amazonaws.com/123456789012/my-queue" \
     -e AWS_REGION=us-east-1 -e AWS_ACCESS_KEY_ID -e AWS_SECRET_ACCESS_KEY g4t2-logging:latest

For local development with LocalStack set AWS_ENDPOINT_URL to LocalStack SQS endpoint.

Notes:
- This service currently just logs messages — extend `process_message` to persist into DB or forward to observability systems.
