variable "common_tags" {
  description = "resource common tags"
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