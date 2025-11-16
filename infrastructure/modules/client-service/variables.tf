variable "region" {
  type = string
}

variable "vpc_id" {
  type = string
}

variable "private_subnet_ids" {
  type = list(string)
}

variable "target_group_arn" {
  description = "arn of target group for clients"
  type        = string
}

variable "alb_sg_id" {
  description = "id of alb's security group"
  type        = string
}

variable "client_service_access_key" {
  description = "AWS access key for client service"
  type        = string
  sensitive   = true
}

variable "client_service_secret_key" {
  description = "AWS secrets key for client service"
  type        = string
  sensitive   = true
}

variable "clientdb_username" {
  description = "Username for Postgres client db"
  type        = string
  sensitive   = true
}

variable "clientdb_password" {
  description = "Password for Postgres client db"
  type        = string
  sensitive   = true
}

variable "alb_arn_suffix" {
  description = "ARN suffix of the ALB used for CloudWatch metrics"
  type        = string
}

variable "clients_tg_arn_suffix" {
  description = "ARN suffix of the target group for clients service"
  type        = string
}

variable "sqs_queue_url" {
  description = "URL of the SQS queue used for logging/events"
  type        = string
  default     = ""
}

variable "sqs_queue_arn" {
  description = "ARN of the SQS queue used for logging/events (optional, used to scope IAM permissions)"
  type        = string
  default     = ""
}

variable "ses_sender_email" {
  description = "SES sender email address to use for outgoing mail"
  type        = string
  default     = ""
}

variable "api_gateway_endpoint" {
  description = "api gateway"
  type = string
}

variable "environment" {
  type = string
  default = "dev"
}