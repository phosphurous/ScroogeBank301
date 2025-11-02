output "queue_url" {
  description = "The URL/ID of the created SQS queue"
  value       = aws_sqs_queue.my_queue.id
}
