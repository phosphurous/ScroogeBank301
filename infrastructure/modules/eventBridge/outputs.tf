output "eventbridge_rule_name" {
  value = aws_cloudwatch_event_rule.sync_schedule.name
}

output "api_destination_endpoint" {
  value = aws_cloudwatch_event_api_destination.sync_api.invocation_endpoint
}