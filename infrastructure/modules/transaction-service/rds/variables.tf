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

#FOR EC2 SEC GROUP - to allow ec2 only
#variable "ec2_security_group_id" {
#  description = "EC2 security group ID for RDS ingress"
#  type        = string
#}