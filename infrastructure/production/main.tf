module "vpc" {
  source             = "../modules/vpc"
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
  source          = "../modules/networking"
  vpc_name        = var.vpc_name
  public_subnets  = module.vpc.public_subnet_ids
  private_subnets = module.vpc.private_subnet_ids
  common_tags     = local.common_tags
  vpc_id          = module.vpc.vpc_id
  vpc_cidr_block  = var.vpc_cidr_block
  environment     = var.environment
}

#module "lambda_alert" {
#  source = "../modules/lambdaAlert"
#  teams_webhook_url = var.teams_webhook_url
#}

# -- FRONTEND -- 
module "frontend-s3" {
  source               = "../modules/frontend-s3"
  bucket_name          = var.bucket_name
  frontend_source_path = var.frontend_source_path
  build_path           = "${var.frontend_source_path}/dist"
  frontend_access_key  = var.frontend_access_key
  frontend_secret_key  = var.frontend_secret_key
  environment          = var.environment
  alb_dns_name         = module.networking.api_gateway_endpoint
}

# -- LOGGING --
module "SQS" {
  source     = "../modules/sqs"
  queue_name = var.queue_name
}

module "SES" {
  source = "../modules/ses"
  # Pass the SES-specific variables required by the module
  ses_domain = var.ses_domain
  ses_email  = var.ses_email
}

module "logging" {
  source                    = "../modules/logging"
  ami_id                    = "ami-0827b3068f1548bf6"
  tags                      = local.common_tags
  instance_type             = var.instance_type
  queue_arn                 = module.SQS.queue_arn
  queue_url                 = module.SQS.queue_url
  vpc_id                    = module.vpc.vpc_id
  alb_sg_id                 = module.networking.alb_sg_id
  subnet_az1                = module.vpc.private_subnet_ids[0]
  subnet_az2                = module.vpc.private_subnet_ids[1]
  target_group_arn          = module.networking.logging_tg_arn
  db_subnet_ids             = module.vpc.private_subnet_ids
  logging_db_username       = var.logging_db_username
  logging_db_password       = var.logging_db_password
  github_username           = var.github_username
  github_token              = var.github_token
  api_gateway_endpoint      = module.networking.api_gateway_endpoint
  region                    = var.region
  client_service_access_key = var.client_service_access_key
  client_service_secret_key = var.client_service_secret_key
}

# -- USER SERVICE --
module "user-service" {
  source                 = "../modules/user-service"
  common_tags            = local.common_tags
  environment            = var.environment
  admin_email            = var.admin_email
  admin_default_password = var.admin_default_password
  frontend_domain        = module.frontend-s3.website_url
  ami                    = "ami-0827b3068f1548bf6"
  instance_type          = "t3.micro"
  vpc_id                 = module.vpc.vpc_id
  subnet_az1             = module.vpc.private_subnet_ids[0]
  subnet_az2             = module.vpc.private_subnet_ids[1]
  target_group_arn       = module.networking.users_tg_arn
  alb_sg_id              = module.networking.alb_sg_id
}

# -- CLIENT SERVICE --
module "client-service" {
  source                    = "../modules/client-service"
  vpc_id                    = module.vpc.vpc_id
  private_subnet_ids        = module.vpc.private_subnet_ids
  public_subnet_ids         = module.vpc.public_subnet_ids
  target_group_arn          = module.networking.clients_tg_arn
  alb_sg_id                 = module.networking.alb_sg_id
  client_service_access_key = var.client_service_access_key
  client_service_secret_key = var.client_service_secret_key
  clientdb_username         = var.clientdb_username
  clientdb_password         = var.clientdb_password
  alb_arn_suffix            = module.networking.alb_arn_suffix
  clients_tg_arn_suffix     = module.networking.clients_tg_arn_suffix
  region                    = var.region
  # Wire SQS queue URL and SES sender from top-level modules/vars so userdata can inject them
  sqs_queue_url    = module.SQS.queue_url
  ses_sender_email = var.ses_email
  # Pass the SQS queue ARN so the module can scope IAM permissions
  sqs_queue_arn = module.SQS.queue_arn
}

module "cloudwatch_client" {
  source            = "../modules/monitoring"
  teams_webhook_url = var.teams_webhook_url

  asg_name              = module.client-service.asg_name
  scale_up_policy_arn   = module.client-service.scale_up_policy_arn
  scale_down_policy_arn = module.client-service.scale_down_policy_arn
}

# -- TRANSACTION SERVICE --
module "transaction-service" {
  source = "../modules/transaction-service"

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
  sftp_password        = var.sftp_password

  depends_on = [module.networking]
}

module "cloudwatch_transaction" {
  source            = "../modules/monitoring"
  teams_webhook_url = var.teams_webhook_url

  asg_name              = module.transaction-service.asg_name
  scale_up_policy_arn   = module.transaction-service.scale_up_policy_arn
  scale_down_policy_arn = module.transaction-service.scale_down_policy_arn
}

# -- CHATBOT SERVICE -- 
module "chatbot-service" {
  source          = "../modules/chatbot-service"
  ami             = "ami-0609186b60570e9c9"
  instance_type   = "t3.micro"
  tags            = local.common_tags
  env             = var.environment
  vpc_id          = module.vpc.vpc_id
  frontend_domain = module.frontend-s3.website_url

  backend_service_domain = module.networking.api_gateway_endpoint

  subnet_az1       = module.vpc.private_subnet_ids[0]
  subnet_az2       = module.vpc.private_subnet_ids[1]
  target_group_arn = module.networking.chatbot_tg_arn
  alb_sg_id        = module.networking.alb_sg_id
}

module "cloudwatch_chatbot" {
  source            = "../modules/monitoring"
  teams_webhook_url = var.teams_webhook_url

  asg_name              = module.chatbot-service.asg_name
  scale_up_policy_arn   = module.chatbot-service.scale_up_policy_arn
  scale_down_policy_arn = module.chatbot-service.scale_down_policy_arn
}

module "waf" {
  source = "../modules/waf"
  # to be replaced with api gateway arn
  resource_arn = module.networking.alb_arn
}