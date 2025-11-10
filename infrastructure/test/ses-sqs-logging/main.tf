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
  count         = var.enable_logging ? 1 : 0
  source        = "../../modules/logging"
  ami_id        = var.ami_id
  instance_type = var.instance_type
  queue_arn     = module.sqs.queue_arn
  user_data     = var.user_data
}