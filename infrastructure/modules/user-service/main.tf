module "cognito" {
  source                 = "./cognito"
  environment            = var.environment
  service_tags           = local.user_service_tags
  admin_email            = var.admin_email
  admin_default_password = var.admin_default_password
  frontend_domain        = var.frontend_domain
}


module "ec2_instances" {
  source            = "./ec2"
  max_size          = 6
  service_tags      = local.user_service_tags
  ami               = "ami-0609186b60570e9c9"
  instance_type     = var.instance_type
  vpc_id            = var.vpc_id
  subnet_az1        = var.subnet_az1
  subnet_az2        = var.subnet_az2
  frontend_domain   = var.frontend_domain
  cognito_client_id = module.cognito.cognito_client_id
  user_pool_id      = module.cognito.user_pool_id
  target_group_arn  = var.target_group_arn
  alb_sg_id         = var.alb_sg_id
}
