variable "service_tags" {
  description = "resource common tags"
  type        = map(string)
}

variable "ami" {
  description = "amazon resource image"
  type        = string
}

variable "instance_type" {
  description = "instance type"
  type        = string
}
variable "subnet_az1" {
  description = "availablility zone 1 subnet id"
  type        = string
}
variable "subnet_az2" {
  description = "availability zone 2 subnet id"
  type        = string
}

variable "max_size" {
  description = "maximum number of instances allowed in ASG"
  type        = number
}
variable "frontend_domain" {
  description = "Cloudfront domain of frontend"
  type        = string
}
variable "cognito_client_id" {
  description = "The ID of the Cognito user pool client"
  type        = string
}

variable "user_pool_id" {
  description = "The ID of the Cognito user pool"
  type        = string
}
variable "vpc_id" {
  description = "id of vpc"
  type        = string
}
variable "target_group_arn" {
  description = "arn of target group for users"
  type        = string
}
variable "alb_sg_id" {
  description = "id of alb's security group"
  type        = string
}

variable "environment" {
  type = string
  default = "dev"
}