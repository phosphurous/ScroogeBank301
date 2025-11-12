variable "teams_webhook_url" {
  description = "Microsoft Teams webhook URL"
  type        = string
  sensitive   = true
}

variable "asg_name" {
  description = "Auto Scaling Group name"
  type        = string
}

variable "scale_up_policy_arn" {
  description = "Scale up policy ARN"
  type        = string
}

variable "scale_down_policy_arn" {
  description = "Scale down policy ARN"
  type        = string
}
