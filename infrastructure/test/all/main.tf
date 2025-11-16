terraform {
  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = "~> 4.16"
    }
  }

  required_version = ">= 1.2.0"
}

# provider "aws" {
#   region  = "ap-southeast-1"
# }

provider "aws" {
  access_key                  = "test"
  secret_key                  = "test"
  region                      = var.region
  s3_use_path_style           = false
  skip_credentials_validation = true
  skip_metadata_api_check     = true
  skip_requesting_account_id  = true

  endpoints {
    apigateway      = "http://localhost:4566"
    apigatewayv2    = "http://localhost:4566"
    autoscaling     = "http://localhost:4566"
    cloudformation  = "http://localhost:4566"
    cloudfront      = "http://localhost:4566"
    cloudwatch      = "http://localhost:4566"
    cognitoidentity = "http://localhost:4566"
    cognitoidp      = "http://localhost:4566"
    dynamodb        = "http://localhost:4566"
    ec2             = "http://localhost:4566"
    elb             = "http://localhost:4566"
    elbv2           = "http://localhost:4566"
    es              = "http://localhost:4566"
    elasticache     = "http://localhost:4566"
    events          = "http://localhost:4566"
    iam             = "http://localhost:4566"
    lambda          = "http://localhost:4566"
    rds             = "http://localhost:4566"
    route53         = "http://localhost:4566"
    s3              = "http://s3.localhost.localstack.cloud:4566"
    secretsmanager  = "http://localhost:4566"
    ses             = "http://localhost:4566"
    sesv2           = "http://localhost:4566"
    sns             = "http://localhost:4566"
    sqs             = "http://localhost:4566"
    ssm             = "http://localhost:4566"
    stepfunctions   = "http://localhost:4566"
    sts             = "http://localhost:4566"
    wafv2           = "http://localhost:4566"
  }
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
  # frontend_domain = module.frontend-s3.cloudfront_url
  frontend_domain = "https://example.com"
  ami             = "ami-df5de72bdb3b"
  instance_type   = "t3.micro"
  vpc_id          = module.vpc.vpc_id

  # put in public subnet only for testing
  # subnet_az1     = module.vpc.public_subnet_ids[0]
  # subnet_az2     = module.vpc.public_subnet_ids[1]
  subnet_az1       = module.vpc.private_subnet_ids[0]
  subnet_az2       = module.vpc.private_subnet_ids[1]
  target_group_arn = module.networking.users_tg_arn
  alb_sg_id        = module.networking.alb_sg_id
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
  #subnet_az1     = module.vpc.public_subnet_ids[0]
  #subnet_az2     = module.vpc.public_subnet_ids[1]

  subnet_az1       = module.vpc.private_subnet_ids[0]
  subnet_az2       = module.vpc.private_subnet_ids[1]
  target_group_arn = module.networking.transactions_tg_arn
  alb_sg_id        = module.networking.alb_sg_id

  eventbridge_api_key  = ""
  api_gateway_endpoint = "http://localhost:4566"

  depends_on = [module.networking]

}