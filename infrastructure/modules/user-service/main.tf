module "cognito" {
  source = "./cognito"
  environment = var.environment
  service_tags =  local.user_service_tags
  admin_email = var.admin_email
  admin_default_password=var.admin_default_password
  frontend_domain = var.frontend_domain
}


module "ec2_instances" {
  source = "./ec2"
  max_size = 6
  service_tags = local.user_service_tags
  ami = "ami-df5de72bdb3b"
  instance_type = var.instance_type
  subnet_az1 = var.subnet_az1
  subnet_az2 = var.subnet_az2
}
