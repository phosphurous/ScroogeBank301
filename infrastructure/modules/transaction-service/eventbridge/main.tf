# Connection (no auth)
#resource "aws_cloudwatch_event_connection" "no_auth" {
#  name               = "no-auth-connection"
#  authorization_type = "BASIC"

#  auth_parameters {
#    basic {
#      username = "dummy-user"
#      password = "dummy-pass"
#    }
#  }
#}

resource "aws_cloudwatch_event_connection" "api_key_auth" {
  name               = "api-key-connection"
  authorization_type = "API_KEY"

  auth_parameters {
    api_key {
      key   = "X-API-Key"
      value = var.api_key
    }
  }
}

# API Destination
resource "aws_cloudwatch_event_api_destination" "sync_api" {
  name                = "transactions-sync-api"
  #connection_arn      = aws_cloudwatch_event_connection.no_auth.arn
  connection_arn      = aws_cloudwatch_event_connection.api_key_auth.arn
  invocation_endpoint = "${var.api_gateway_endpoint}/api/sync" 
  http_method         = "GET"
  invocation_rate_limit_per_second = 1
}

# Schedule Rule (every 30 minutes)
resource "aws_cloudwatch_event_rule" "sync_schedule" {
  name                = "sync-transactions-every-30min"
  description         = "Runs every 30 minutes to sync transactions"
  schedule_expression = "rate(2 minutes)"
}

# Target (link rule → API destination)
resource "aws_cloudwatch_event_target" "sync_target" {
  rule      = aws_cloudwatch_event_rule.sync_schedule.name
  arn       = aws_cloudwatch_event_api_destination.sync_api.arn
  role_arn  = var.eventbridge_role_arn
  http_target {
    path_parameter_values = []
    header_parameters     = {}
    query_string_parameters = {}
  }
}
