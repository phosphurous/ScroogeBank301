output "queue_url" {
<<<<<<< HEAD
  description = "The URL of the created SQS queue"
  value       = aws_sqs_queue.my_queue.url
}

output "queue_arn" {
  description = "ARN of the created SQS queue"
  value       = aws_sqs_queue.my_queue.arn
=======
  description = "The URL/ID of the created SQS queue"
  value       = aws_sqs_queue.my_queue.id
>>>>>>> dff4016 (rebase on main)
}
