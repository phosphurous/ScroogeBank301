variable "ec2_private_ip" {
  type = string
}

variable "service_port" {
  type    = number
  default = 8080
}

variable "eventbridge_role_arn" {
  type        = string
  description = "ARN of manually created EventBridge IAM role"
}