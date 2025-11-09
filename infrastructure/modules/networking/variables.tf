variable "vpc_name" {
  description = "name of vpc"
  type        = string
}

variable "vpc_id" {
  description = "id of vpc"
  type        = string
}

variable "public_subnets" {
  description = "id of public_subnets"
  type        = list(string)
}
variable "private_subnets" {
  description = "id of private_subnets"
  type        = list(string)
}

variable "common_tags" {
  description = "Common tags inherited from the root module"
  type        = map(string)
}
variable "vpc_cidr_block" {
  description = "vpc cidr block"
  type        = string
}

variable "environment" {
  description = "Deployment environment (e.g., local, dev, prod) used to suffix resource names to avoid collisions"
  type        = string
}
