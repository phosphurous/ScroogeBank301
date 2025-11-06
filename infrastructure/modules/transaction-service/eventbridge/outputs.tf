output "api_destination_arn" {
  value = aws_cloudwatch_event_api_destination.sync_api.arn
}

output "api_endpoint" {
  value = aws_cloudwatch_event_api_destination.sync_api.invocation_endpoint
}