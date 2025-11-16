variable "teams_webhook_url" {
  description = "Microsoft Teams webhook URL"
  type        = string
  sensitive   = true
}

variable "asg_name" {
  description = "Name of ASG"
  type        = string
}