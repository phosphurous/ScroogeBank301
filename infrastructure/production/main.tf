module "vpc" {
  source = "../modules/vpc"
  environment = var.environment
  vpc_name = var.vpc_name
  vpc_cidr_block = var.vpc_cidr_block
  availability_zone1 = var.availability_zone1
  availability_zone2 = var.availability_zone2

  public_subnet1_cidr = var.public_subnet1_cidr
  public_subnet2_cidr = var.public_subnet2_cidr
  private_subnet1_cidr = var.private_subnet1_cidr
  private_subnet2_cidr = var.private_subnet2_cidr
}

module "networking" {
  source = "../modules/networking"
  vpc_name = var.vpc_name
  public_subnets = module.vpc.public_subnet_ids
  private_subnets = module.vpc.private_subnet_ids
  common_tags = local.common_tags
  vpc_id = module.vpc.vpc_id
  vpc_cidr_block = var.vpc_cidr_block
}

module "ec2_instances" {
 source = "../modules/ec2"
 instances = {
  backend_transaction = {
    instance_type = "t3.micro"
    subnet_id     = module.vpc.private_subnet_ids[0]
    ami_id        = "ami-df5de72bdb3b"
    tags = {
      env  = "dev"
      role = "web"
    }
  }

  backend_chatbot = {
    instance_type = "t3.micro"
    subnet_id     = module.vpc.private_subnet_ids[0]
    ami_id        = "ami-df5de72bdb3b"
    tags = {
       env  = "dev"
       role = "web"
    }
  }
 }

}

module "lambda_alert" {
  source = "../modules/lambdaAlert"
  teams_webhook_url = var.teams_webhook_url
}

module "eventbridge_sync" {
  source       = "../modules/eventBridge"
  api_endpoint = var.transactions_sync_api
  aws_region = "ap-southeast-1"
}

module "frontend-s3" {
  source="../modules/frontend-s3"
  # count = 0 #skip

  bucket_name = "g4t2-frontend-bucket"
  build_path  = "../../frontend/dist"
  access_key = var.access_key
  secret_key = var.secret_key
  api_alb_dns_name     = module.networking.alb_dns_name
  api_alb_use_https    = false        # flip true if ALB has HTTPS listener
  api_cache_disable    = true

  # SPA should call via CloudFront path
  api_base_url         = "/api"
}

module "user-service" {
  source = "../modules/user-service"
  common_tags = local.common_tags
  environment = var.environment
  admin_email = var.admin_email
  admin_default_password=var.admin_default_password
  frontend_domain = module.frontend-s3.website_url
  ami         = "ami-df5de72bdb3b"
  instance_type = "t3.micro"  
  vpc_id = module.vpc.vpc_id  
  subnet_az1     = module.vpc.private_subnet_ids[0]
  subnet_az2     = module.vpc.private_subnet_ids[1]
  target_group_arn = module.networking.users_tg_arn
  alb_sg_id = module.networking.alb_sg_id
}