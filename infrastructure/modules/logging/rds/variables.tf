variable "logging_db_username" {
  description = "Database username for RDS"
  type        = string
  default     = "postgresadmin"
}

variable "logging_db_password" {
  description = "Database password for RDS"
  type        = string
  sensitive   = true
}

variable "tags" {
  description = "Tags to apply to RDS resources"
  type        = map(string)
  default     = {}
}

variable "vpc_id" {
  description = "Custom VPC ID"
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

variable "environment" {
  type = string
  default = "dev"
}