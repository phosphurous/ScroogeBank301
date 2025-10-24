# Connection (no auth)
resource "aws_cloudwatch_event_connection" "no_auth" {
  name               = "no-auth-connection"
  authorization_type = "BASIC"

  auth_parameters {
    api_key {
      key   = "x-api-key" #"none"
      value = "dummy-value" #"none"
    }
  }
}

# API Destination
resource "aws_cloudwatch_event_api_destination" "sync_api" {
  name                = "transactions-sync-api"
  connection_arn      = aws_cloudwatch_event_connection.no_auth.arn
  invocation_endpoint = var.api_endpoint
  http_method         = "GET"
  invocation_rate_limit_per_second = 1
}

# Schedule Rule (every 30 minutes)
resource "aws_cloudwatch_event_rule" "sync_schedule" {
  name                = "sync-transactions-every-30min"
  description         = "Runs every 30 minutes to sync transactions"
  schedule_expression = "rate(30 minutes)"
}

# Target (link rule → API destination)
resource "aws_cloudwatch_event_target" "sync_target" {
  rule      = aws_cloudwatch_event_rule.sync_schedule.name
  arn       = aws_cloudwatch_event_api_destination.sync_api.arn
  role_arn  = aws_iam_role.eventbridge_invoke_role.arn
}
