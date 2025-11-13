# variable "transaction_instance_id" {
#   description = "Transaction service EC2 instance ID"
#   type        = string
# }

variable "lambda_arn" {
  description = "Lambda ARN for notifications"
  type        = string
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

