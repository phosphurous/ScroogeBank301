resource "aws_instance" "logging_service" {
  ami                  = var.ami_id
  instance_type        = var.instance_type
  iam_instance_profile = aws_iam_instance_profile.logging_profile.name

  tags = {
    Name = "LoggingService"
  }
}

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

resource "aws_iam_instance_profile" "logging_profile" {
  name = "logging-instance-profile-${var.environment}"
  role = aws_iam_role.logging_role.name
}
