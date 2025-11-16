module "ec2" {
  source = "./ec2"

  vpc_id          = var.vpc_id
  subnet_az1      = var.subnet_az1
  subnet_az2      = var.subnet_az2
  alb_sg_id       = var.alb_sg_id
  instance_type   = var.instance_type
  github_username = var.github_username
  github_token    = var.github_token
  tags            = var.tags
  queue_arn       = var.queue_arn

  db_host             = module.rds.db_address
  db_name             = module.rds.db_name
  db_port             = module.rds.db_port
  logging_db_password = var.logging_db_password
  logging_db_username = var.logging_db_username
  sqs_queue_url       = var.queue_url
  region              = var.region

  target_group_arn = var.target_group_arn

  depends_on = [module.rds]
}

module "rds" {
  source = "./rds"
  #vpc_id     = var.vpc_id
  #subnet_ids = [var.subnet_az1, var.subnet_az2]

  tags                = var.tags
  logging_db_username = var.logging_db_username
  logging_db_password = var.logging_db_password

  vpc_id     = var.vpc_id
  subnet_az1 = var.subnet_az1
  subnet_az2 = var.subnet_az2
}
