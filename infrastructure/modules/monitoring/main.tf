# Lambda module
module "lambda" {
  source = "./lambda"

  teams_webhook_url = var.teams_webhook_url
  asg_name = var.asg_name
}

# CloudWatch alarms module
module "cloudwatch" {
  source = "./cloudwatch"
  
  lambda_arn            = module.lambda.lambda_arn

  asg_name              = var.asg_name
  scale_up_policy_arn   = var.scale_up_policy_arn
  scale_down_policy_arn = var.scale_down_policy_arn
}
