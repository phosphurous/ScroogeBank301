# ========================
# EC2 / ASG
# ========================
variable "instance_type" {
  description = "EC2 instance type"
  type        = string
}

variable "max_size" {
  description = "Maximum number of instances in Auto Scaling Group"
  type        = number
  default     = 1
}

variable "min_size" {
  description = "Minimum number of instances in Auto Scaling Group"
  type        = number
  default     = 1
}

variable "desired_capacity" {
  description = "Desired number of instances in Auto Scaling Group"
  type        = number
  default     = 1
}

variable "tags" {
  description = "Tags to apply to EC2 resources"
  type        = map(string)
  default     = {}
}

variable "github_username" {
  description = "GitHub username for GHCR login"
  type        = string
  sensitive   = true
}

variable "github_token" {
  description = "GitHub Personal Access Token (PAT) for GHCR"
  type        = string
  sensitive   = true
}

variable "db_host" {
  type = string
}

variable "logging_db_password" {
  type      = string
  sensitive = true
}

variable "db_port" {
  type    = number
  default = 5432
}

variable "logging_db_username" {
  type = string
}

variable "db_name" {
  type    = string
  default = "loggingdb"
}

variable "sqs_queue_url" {
  description = "SQS queue URL to consume logging events"
  type        = string
}

variable "region" {
  description = "AWS region for the logging service"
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

variable "alb_sg_id" {
  description = "ALB security group ID"
  type        = string
}

variable "target_group_arn" {
  description = "ARN of the ALB target group"
  type        = string
}

variable "queue_arn" {
  description = "ARN of the SQS queue the logging service will consume from"
  type        = string
}