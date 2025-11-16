variable "region" {
  description = "AWS region to deploy resources"
  type        = string
}

variable "vpc_cidr_block" {
  description = "CIDR block for the VPC"
  type        = string
}

variable "public_subnet1_cidr" {
  description = "CIDR block for the 1st public subnet"
  type        = string
}

variable "public_subnet2_cidr" {
  description = "CIDR block for the 2nd public subnet"
  type        = string
}

variable "private_subnet1_cidr" {
  description = "CIDR block for the 1st private subnet"
  type        = string
}

variable "private_subnet2_cidr" {
  description = "CIDR block for the 2nd public subnet"
  type        = string
}

variable "availability_zone1" {
  description = "First availability zone"
  type        = string
}

variable "availability_zone2" {
  description = "Second availability zone"
  type        = string
}

variable "vpc_name" {
  description = "Name of the VPC"
  type        = string
}

variable "environment" {
  description = "Deployment environment"
  type        = string
}
variable "base_tag" {
  description = "resource base tag"
  type        = string
}

variable "admin_email" {
  description = "Email to use when creating admin"
  type        = string
  sensitive   = true
}

variable "admin_default_password" {
  description = "Default password to use when creating superadmin"
  type        = string
}

variable "bucket_name" {
  type = string
}

variable "access_key" {
  type = string
}

variable "secret_key" {
  type = string
}

variable "frontend_access_key" {
  description = "AWS access key"
  type        = string
}

variable "frontend_secret_key" {
  description = "AWS secret key"
  type        = string
}

variable "frontend_source_path" {
  description = "absolute path to frontend source code"
  type        = string
}

variable "queue_name" {
  description = "Name of the SQS queue to create"
  type        = string
  default     = "g4t2-test-logging-queue"
}

variable "ses_domain" {
  description = "Domain to verify with SES (optional; leave as example.com to skip real DNS)."
  type        = string
  default     = "example.com"
}

variable "ses_email" {
  description = "Email address to verify with SES (must be accessible to click verification link)."
  type        = string
}

variable "ami_id" {
  description = "AMI ID for the logging EC2 instance (e.g., Amazon Linux 2)."
  type        = string
  default     = "ami-0a277168b24e51187"
}

variable "instance_type" {
  description = "EC2 instance type for the logging service."
  type        = string
  default     = "t3.micro"
}

variable "user_data" {
  description = "Optional user data to bootstrap the logging service instance."
  type        = string
  default     = "#!/bin/bash\necho 'Logging service test instance booted' > /var/log/logging-service-init.log\n"
}

variable "enable_logging" {
  type    = bool
  default = true
}

variable "db_username" {
  description = "Database username for transaction-service"
  type        = string
  default     = "postgresadmin"
}

variable "db_password" {
  description = "Database password for transaction-service"
  type        = string
  sensitive   = true
}

variable "github_username" {
  type = string
}

variable "github_token" {
  type = string
}

variable "client_service_access_key" {
  type      = string
  sensitive = true
}

variable "client_service_secret_key" {
  type      = string
  sensitive = true
}

variable "eventbridge_api_key" {
  description = "API key for EventBridge authentication"
  type        = string
  sensitive   = true
}

variable "teams_webhook_url" {
  description = "Microsoft Teams webhook URL"
  type        = string
  sensitive   = true
}

variable "logging_db_username" {
  description = "Database username for logging service"
  type        = string
}

variable "logging_db_password" {
  description = "Database password for logging service"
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

