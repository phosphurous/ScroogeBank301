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

#variable "vpc_id" {
#  description = "VPC ID where EC2 and RDS will be launched"
#  type        = string
#}

#variable "subnet_az1" {
#  description = "Subnet ID for availability zone 1"
#  type        = string
#}

#variable "subnet_az2" {
#  description = "Subnet ID for availability zone 2"
#  type        = string
#}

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
