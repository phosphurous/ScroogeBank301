output "queue_url" {
  description = "The URL of the created SQS queue"
  value       = aws_sqs_queue.my_queue.url
}

output "queue_arn" {
  description = "ARN of the created SQS queue"
  value       = aws_sqs_queue.my_queue.arn
}
