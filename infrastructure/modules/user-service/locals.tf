locals {
  user_service_tags = merge(
    var.common_tags,
    {
      Service-Name = "UserService"
      Managed-By   = "Terraform"
    }
  )
}