CREATE EXTENSION IF NOT EXISTS "uuid-ossp";

-- NOTE: This table was extended for Feature 3 (Agent & Client Communication Logging).
-- New explicit, queryable columns were added so that analytics / status lookups
-- do not require JSON extraction at query time.
-- Backwards compatibility: existing code that only inserts (message_id,data) still works.

CREATE TABLE IF NOT EXISTS sqs_logs (
    id                UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    message_id        text,                    -- SQS message id
    correlation_id    text,                    -- Correlates related events (transaction + communications)
    event_type        text,                    -- e.g. client.created, client.updated, communication.sent
    event_category    text,                    -- normalized category: client|communication|other
    source_service    text,                    -- emitting service (clients-service, notification-service, etc.)
    client_id         text,                    -- optional client id for filtering
    transaction_id    text,                    -- optional business transaction id
    communication_id  text,                    -- optional email/notification id
    status            text,                    -- SUCCESS|FAILURE|PENDING
    latency_ms        integer,                 -- measured end-to-end latency (if provided by producer)
    retries           integer,                 -- number of delivery / processing retries (if provided)
    data              jsonb NOT NULL,          -- full original payload for audit
    received_at       timestamp NOT NULL DEFAULT now()
);

-- Helpful indices for common lookups
CREATE INDEX IF NOT EXISTS idx_sqs_logs_received_at       ON sqs_logs (received_at);
CREATE INDEX IF NOT EXISTS idx_sqs_logs_client_id_time    ON sqs_logs (client_id, received_at DESC);
CREATE INDEX IF NOT EXISTS idx_sqs_logs_event_type_time   ON sqs_logs (event_type, received_at DESC);
CREATE INDEX IF NOT EXISTS idx_sqs_logs_correlation_id    ON sqs_logs (correlation_id);
