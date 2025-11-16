variable "eventbridge_role_arn" {
  type        = string
  description = "ARN of manually created EventBridge IAM role"
}

variable "api_gateway_endpoint" {
  description = "HTTPS endpoint from API Gateway (e.g., https://abc123.execute-api.us-east-1.amazonaws.com)"
  type        = string
}

variable "api_key" {
  description = "API key for EventBridge authentication"
  type        = string
  sensitive   = true
}

variable "environment" {
  type = string
  default = "dev"
}