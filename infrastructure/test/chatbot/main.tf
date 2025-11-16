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
  region = "ap-southeast-1"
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