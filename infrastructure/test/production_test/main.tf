terraform {
  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = "~> 4.16"
    }
  }

  required_version = ">= 1.2.0"
}

provider "aws" {
  region  = "ap-southeast-1"
  profile = "shawn"
}

module "vpc" {
  source             = "../../modules/vpc"
  environment        = var.environment
  vpc_name           = var.vpc_name
  vpc_cidr_block     = var.vpc_cidr_block
  availability_zone1 = var.availability_zone1
  availability_zone2 = var.availability_zone2

  public_subnet1_cidr  = var.public_subnet1_cidr
  public_subnet2_cidr  = var.public_subnet2_cidr
  private_subnet1_cidr = var.private_subnet1_cidr
  private_subnet2_cidr = var.private_subnet2_cidr
}

module "networking" {
  source          = "../../modules/networking"
  vpc_name        = var.vpc_name
  public_subnets  = module.vpc.public_subnet_ids
  private_subnets = module.vpc.private_subnet_ids
  common_tags     = local.common_tags
  vpc_id          = module.vpc.vpc_id
  vpc_cidr_block  = var.vpc_cidr_block
  environment     = var.environment
}

module "user-service" {
  source                 = "../../modules/user-service"
  common_tags            = local.common_tags
  environment            = var.environment
  admin_email            = var.admin_email
  admin_default_password = var.admin_default_password
  frontend_domain        = module.frontend-s3.website_url
  ami                    = "ami-0827b3068f1548bf6"
  instance_type          = "t3.micro"
  vpc_id                 = module.vpc.vpc_id

  # put in public subnet only for testing
  # subnet_az1     = module.vpc.public_subnet_ids[0]
  # subnet_az2     = module.vpc.public_subnet_ids[1]
  subnet_az1       = module.vpc.private_subnet_ids[0]
  subnet_az2       = module.vpc.private_subnet_ids[1]
  target_group_arn = module.networking.users_tg_arn
  alb_sg_id        = module.networking.alb_sg_id
}

module "frontend-s3" {
  source               = "../../modules/frontend-s3"
  bucket_name          = var.bucket_name
  frontend_source_path = var.frontend_source_path
  build_path           = "${var.frontend_source_path}/dist"
  frontend_access_key  = var.frontend_access_key
  frontend_secret_key  = var.frontend_secret_key
  environment          = var.environment
  alb_dns_name         = module.networking.alb_dns_name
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

module "client_service" {
  source                    = "../../modules/client-service"
  vpc_id                    = module.vpc.vpc_id
  private_subnet_ids        = module.vpc.private_subnet_ids
  target_group_arn          = module.networking.clients_tg_arn
  alb_sg_id                 = module.networking.alb_sg_id
  client_service_access_key = var.client_service_access_key
  client_service_secret_key = var.client_service_secret_key
  clientdb_username         = var.clientdb_username
  clientdb_password         = var.clientdb_password
}

module "transaction-service" {
  source = "../../modules/transaction-service"

  # EC2 configuration
  instance_type = var.instance_type

  # GHCR/Docker configuration
  github_username = var.github_username
  github_token    = var.github_token

  # Database credentials
  db_username = var.db_username
  db_password = var.db_password

  # Tags and environment
  tags = local.common_tags
  env  = var.environment

  vpc_id = module.vpc.vpc_id

  # put in public subnet only for testing
  # subnet_az1     = module.vpc.public_subnet_ids[0]
  # subnet_az2     = module.vpc.public_subnet_ids[1]

  subnet_az1       = module.vpc.private_subnet_ids[0]
  subnet_az2       = module.vpc.private_subnet_ids[1]
  target_group_arn = module.networking.transactions_tg_arn
  alb_sg_id        = module.networking.alb_sg_id

  api_gateway_endpoint = module.networking.api_gateway_endpoint
  eventbridge_api_key  = var.eventbridge_api_key

  depends_on = [module.networking]
}

module "chatbot-service" {
  source                = "../../modules/chatbot-service"
  ami                   = "ami-0609186b60570e9c9"
  instance_type         = "t3.micro"
  tags                  = local.common_tags
  env                   = var.environment
  vpc_id                = module.vpc.vpc_id
  frontend_domain       = "https://frontend-example.com"
  client_service_domain = "https://client-example.com"

  # put in public subnet only for testing
  # subnet_az1     = module.vpc.public_subnet_ids[0]
  # subnet_az2     = module.vpc.public_subnet_ids[1]
  subnet_az1       = module.vpc.private_subnet_ids[0]
  subnet_az2       = module.vpc.private_subnet_ids[1]
  target_group_arn = module.networking.chatbot_tg_arn
  alb_sg_id        = module.networking.alb_sg_id
}

module "cloudwatch_chatbot" {
  source            = "../../modules/monitoring"
  teams_webhook_url = var.teams_webhook_url

  # --- Get these values from your new chatbot_service module's outputs ---
  asg_name              = module.chatbot-service.asg_name
  scale_up_policy_arn   = module.chatbot-service.scale_up_policy_arn
  scale_down_policy_arn = module.chatbot-service.scale_down_policy_arn
}

module "cloudwatch_transaction" {
  source = "../modules/monitoring"

  teams_webhook_url = var.teams_webhook_url

  asg_name              = module.transaction-service.asg_name
  scale_up_policy_arn   = module.transaction-service.scale_up_policy_arn
  scale_down_policy_arn = module.transaction-service.scale_down_policy_arn
}