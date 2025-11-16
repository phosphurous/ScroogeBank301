variable "tags" {
  description = "Common tags to apply to all resources"
  type        = map(string)
  default     = {}
}

variable "ami_id" {
  description = "AMI ID for the logging service EC2 instance"
  type        = string
}

variable "instance_type" {
  description = "EC2 instance type for the logging service"
  type        = string
  default     = "t3.micro"
}

variable "queue_arn" {
  description = "ARN of the SQS queue the logging service will consume from"
  type        = string
}

variable "queue_url" {
  description = "URL of the SQS queue the logging service will consume from"
  type        = string
}

variable "enable_rds" {
  description = "Whether to provision an RDS instance for logging storage"
  type        = bool
  default     = true
}

variable "logging_db_name" {
  description = "Initial database name"
  type        = string
  default     = "logging"
}

variable "logging_db_username" {
  description = "Master username for the RDS instance"
  type        = string
}

variable "logging_db_password" {
  description = "Master password for the RDS instance (sensitive)"
  type        = string
}

variable "db_subnet_ids" {
  description = "List of subnet IDs for RDS subnet group"
  type        = list(string)
  default     = []
}

variable "db_vpc_security_group_ids" {
  description = "List of security group ids to attach to RDS"
  type        = list(string)
  default     = []
}

variable "vpc_id" {
  type = string
}

variable "alb_sg_id" {
  description = "id of alb's security group"
  type        = string
}

variable "subnet_az1" {
  description = "Private subnet ID for AZ1"
  type        = string
}

variable "subnet_az2" {
  description = "Private subnet ID for AZ2"
  type        = string
}

variable "region" {
  description = "AWS region where the resources are deployed"
  type        = string
}

variable "api_gateway_endpoint" {
  description = "HTTPS endpoint from API Gateway"
  type        = string
}

variable "target_group_arn" {
  description = "ALB target group ARN"
  type        = string
}

variable "github_username" {
  type = string
}

variable "github_token" {
  type      = string
  sensitive = true
}

variable "client_service_secret_key" {
  type      = string
  sensitive = true
}

variable "client_service_access_key" {
  type      = string
  sensitive = true
}