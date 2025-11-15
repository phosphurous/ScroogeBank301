variable "region" {
  description = "AWS region to deploy resources"
  type        = string
  default     = "ap-southeast-1"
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
  default     = ""
}

variable "enable_logging" {
  description = "When true, create the EC2 logging instance. Set to false to only create SES+SQS resources."
  type        = bool
  default     = false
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

variable "logging_db_username" {
  description = "Database username for logging service"
  type        = string
}

variable "logging_db_password" {
  description = "Database password for logging service"
  type        = string
  sensitive   = true
}

variable "github_username" {
  description = "GitHub username for accessing private repos"
  type        = string
}

variable "github_token" {
  description = "GitHub token for accessing private repos (sensitive)"
  type        = string
  sensitive   = true
}