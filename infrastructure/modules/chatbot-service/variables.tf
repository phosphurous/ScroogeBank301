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
variable "instance_type" {
  description = "instance type of ec2"
  type        = string
}
variable "ami" {
  description = "ami image to use"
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
variable "frontend_domain" {
  description = "Cloudfront domain of frontend"
  type        = string
}
variable "backend_service_domain" {
  description = "DNS name or endpoint for the backend service"
  type        = string
}
# variable "api_gateway_endpoint" {
#   description = "HTTPS endpoint from API Gateway"
#   type        = string
# }