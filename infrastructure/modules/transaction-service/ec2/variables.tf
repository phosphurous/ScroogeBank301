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


# Pass through variables from root
#variable "vpc_id" {
#  description = "VPC ID passed from root module"
#  type        = string
#}

#variable "subnet_ids" {
#  description = "List of subnet IDs for EC2 placement"
#  type        = list(string)
#}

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

variable "db_password" {
  type = string
  sensitive = true
}

variable "db_port" {
  type = number
  default = 5432
}

variable "db_username" {
  type = string
}

variable "db_name" {
  type = string
  default = "transactionsdb"
}

variable "subnet_az1" {
  description = "Private subnet ID for AZ1"
  type        = string
}

variable "alb_sg_id" {
  description = "ALB security group ID"
  type        = string
}