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
}

resource "aws_lb_target_group_attachment" "transaction" {
  target_group_arn = var.target_group_arn
  target_id        = module.ec2.instance_id 
  port             = 8080
}

#module "eventbridge" {
#  source = "./eventbridge"
  
#  api_gateway_endpoint  = aws_apigatewayv2_api.http_api.api_endpoint  # From API Gateway output
#  eventbridge_role_arn  = aws_iam_role.eventbridge_role.arn
#}

# -------------------------------
# EventBridge IAM Role
# -------------------------------
resource "aws_iam_role" "eventbridge_role" {
  name = "eventbridge-api-destination-role"

  assume_role_policy = jsonencode({
    Version = "2012-10-17"
    Statement = [{
      Effect = "Allow"
      Principal = {
        Service = "events.amazonaws.com"
      }
      Action = "sts:AssumeRole"
    }]
  })
}

resource "aws_iam_role_policy" "eventbridge_invoke_api" {
  name = "eventbridge-invoke-api-destination"
  role = aws_iam_role.eventbridge_role.id

  policy = jsonencode({
    Version = "2012-10-17"
    Statement = [{
      Effect   = "Allow"
      Action   = "events:InvokeApiDestination"
      Resource = "*"
    }]
  })
}

# EventBridge module - receives API Gateway endpoint from variable
module "eventbridge" {
  source = "./eventbridge"
  
  api_gateway_endpoint = var.api_gateway_endpoint  # Passed from root module
  eventbridge_role_arn = aws_iam_role.eventbridge_role.arn
  api_key              = var.eventbridge_api_key
}