module "ec2" {
  source       = "./ec2"
  #vpc_id       = var.vpc_id
  #subnet_ids   = [var.subnet_az1, var.subnet_az2]

  vpc_id           = var.vpc_id
  subnet_az1       = var.subnet_az1
  alb_sg_id        = var.alb_sg_id

  instance_type    = var.instance_type
  github_username  = var.github_username
  github_token     = var.github_token
  tags             = var.tags

  db_host     = module.rds.db_address
  db_name     = module.rds.db_name
  db_port     = module.rds.db_port
  db_username = var.db_username
  db_password = var.db_password

  depends_on = [module.rds]
}

module "rds" {
  source      = "./rds"
  #vpc_id     = var.vpc_id
  #subnet_ids = [var.subnet_az1, var.subnet_az2]

  tags        = var.tags
  db_username = var.db_username
  db_password = var.db_password

  vpc_id      = var.vpc_id
  subnet_az1  = var.subnet_az1
  subnet_az2  = var.subnet_az2
  env         = var.env
}

resource "aws_lb_target_group_attachment" "transaction" {
  target_group_arn = var.target_group_arn
  target_id        = module.ec2.instance_id 
  port             = 8080
}

#Together as a set.
#data "aws_caller_identity" "current" {}
#module "eventbridge" {
#  source = "./eventbridge"
  
#  ec2_private_ip       = module.ec2.ec2_private_ip
#  service_port         = 8080
#  eventbridge_role_arn = "arn:aws:iam::${data.aws_caller_identity.current.account_id}:role/EventBridge_Invoke_API"
#}