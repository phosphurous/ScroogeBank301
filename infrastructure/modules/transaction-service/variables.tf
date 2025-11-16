# ========================
# Variables
# ========================
variable "tags" {
  description = "Common tags to apply to all resources"
  type        = map(string)
  default     = {}
}

variable "env" {
  description = "Environment (dev, staging, prod)"
  type        = string
  default     = "dev"
}

variable "instance_type" {
  description = "EC2 instance type"
  type        = string
  default     = "t3.micro"
}

variable "db_username" {
  description = "Database admin username"
  type        = string
  default     = "postgresadmin"
}

variable "db_password" {
  description = "Database admin password"
  type        = string
  sensitive   = true
}

variable "github_username" {
  type = string
}

variable "github_token" {
  type      = string
  sensitive = true
}

variable "vpc_id" {
  description = "Custom VPC ID"
  type        = string
}

variable "alb_sg_id" {
  description = "ALB security group ID"
  type        = string
}

variable "target_group_arn" {
  description = "ALB target group ARN"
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

variable "api_gateway_endpoint" {
  description = "HTTPS endpoint from API Gateway"
  type        = string
}

variable "eventbridge_api_key" {
  description = "API key for EventBridge authentication"
  type        = string
  sensitive   = true
}

variable "sftp_password" {
  description = "Password for SFTP server"
  type        = string
  sensitive   = true
}