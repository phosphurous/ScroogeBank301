variable "common_tags" {
  description = "Common tags inherited from the root module"
  type        = map(string)
}
variable "environment" {
  description = "Deployment environment"
  type        = string
}
variable "admin_email" {
  description = "Email to use when creating superadmin"
  type        = string
}
variable "admin_default_password" {
  description = "Default password to use when creating superadmin"
  type        = string
}
variable "frontend_domain" {
  description = "Cloudfront domain of frontend"
  type        = string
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