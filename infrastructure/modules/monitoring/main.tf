# Lambda module
module "lambda" {
  source = "./lambda"
  
  teams_webhook_url = var.teams_webhook_url
}

# CloudWatch alarms module
module "cloudwatch" {
  source = "./cloudwatch"
  
  transaction_instance_id = var.transaction_instance_id
  lambda_arn              = module.lambda.lambda_arn
}
