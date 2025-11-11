variable "transaction_instance_id" {
  description = "Transaction service EC2 instance ID"
  type        = string
}

variable "lambda_arn" {
  description = "Lambda ARN for notifications"
  type        = string
}
