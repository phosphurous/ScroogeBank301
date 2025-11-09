-- Initializes the table used by the logging service to persist consumed SQS messages
CREATE EXTENSION IF NOT EXISTS "uuid-ossp";

CREATE TABLE IF NOT EXISTS sqs_logs (
    id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    message_id text,
    data jsonb NOT NULL,
    received_at timestamp NOT NULL DEFAULT now()
);

-- Helpful index for time-range queries
CREATE INDEX IF NOT EXISTS idx_sqs_logs_received_at ON sqs_logs (received_at);
