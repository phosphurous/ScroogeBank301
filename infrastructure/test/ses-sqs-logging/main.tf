locals {
  common_tags = {
    Name = "ses-sqs-logging"
  }
}

module "sqs" {
  source     = "../../modules/sqs"
  queue_name = var.queue_name
}

module "ses" {
  source     = "../../modules/ses"
  ses_domain = var.ses_domain
  ses_email  = var.ses_email
}


module "logging" {
  source               = "../../modules/logging"
  ami_id               = "ami-0827b3068f1548bf6"
  tags                 = local.common_tags
  instance_type        = var.instance_type
  queue_arn            = module.sqs.queue_arn
  queue_url            = module.sqs.queue_url
  vpc_id               = module.vpc.vpc_id
  alb_sg_id            = module.networking.alb_sg_id
  subnet_az1           = module.vpc.private_subnet_ids[0]
  subnet_az2           = module.vpc.private_subnet_ids[1]
  target_group_arn     = module.networking.users_tg_arn
  db_subnet_ids        = module.vpc.private_subnet_ids
  logging_db_username  = var.logging_db_username
  logging_db_password  = var.logging_db_password
  github_username      = var.github_username
  github_token         = var.github_token
  api_gateway_endpoint = module.networking.api_gateway_endpoint
  region               = var.region
}