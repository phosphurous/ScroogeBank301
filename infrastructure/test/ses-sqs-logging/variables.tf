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