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

module "ec2_instances" {
 source = "../modules/ec2"

 instances = {
   frontend1 = {
     instance_type = "t3.micro"
     subnet_id     = module.vpc.public_subnet_ids[0]
     ami_id        = "ami-df5de72bdb3b"
     tags = {
       env  = "dev"
       role = "web"
     }
   }

   frontend2 = {
     instance_type = "t3.micro"
     subnet_id     = module.vpc.public_subnet_ids[1]
     ami_id        = "ami-df5de72bdb3b"
     tags = {
       env  = "dev"
       role = "web"
     }
   }
  
   backend1 = {
     instance_type = "t3.micro"
     subnet_id     = module.vpc.private_subnet_ids[0]
     ami_id        = "ami-df5de72bdb3b"
     tags = {
       env  = "dev"
       role = "web"
     }
   }

   backend2 = {
     instance_type = "t3.micro"
     subnet_id     = module.vpc.private_subnet_ids[1]
     ami_id        = "ami-df5de72bdb3b"
     tags = {
       env  = "dev"
       role = "web"
     }
   }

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

module "cognito" {
  source = "../modules/cognito"
  environment = var.environment
  common_tags =  local.common_tags
  admin_email = var.admin_email
  admin_default_password=var.admin_default_password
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
  count = 0 #skip

  bucket_name = "g4t2-frontend-bucket"
  build_path  = "../../frontend/dist"
  domain_name = "scrooge-g4t2.com"
}