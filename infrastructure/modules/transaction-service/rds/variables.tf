variable "db_username" {
  description = "Database username for RDS"
  type        = string
  default     = "postgresadmin"
}

variable "db_password" {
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

variable "env" {
  description = "Environment name used for resource name suffix (e.g., local, dev, prod)"
  type        = string
  default     = "local"
}