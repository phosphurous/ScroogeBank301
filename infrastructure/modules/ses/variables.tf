variable "aws_region" {
  description = "AWS region"
  type        = string
  default     = "us-east-1"
}

variable "ses_domain" {
  description = "Domain for SES verification"
  type        = string
  default     = ""
}

variable "ses_email" {
  description = "Email for SES verification"
  type        = string
}
