variable "api_endpoint" {
  description = "API for transactions sync where EventBridge will call"
  type        = string
}

variable "aws_region" {
  description = "AWS region to deploy"
  type        = string
}