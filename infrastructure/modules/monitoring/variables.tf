variable "transaction_instance_id" {
  description = "Transaction service EC2 instance ID"
  type        = string
}

variable "teams_webhook_url" {
  description = "Microsoft Teams webhook URL"
  type        = string
  sensitive   = true
}