resource "aws_ses_domain_identity" "my_domain" {
  count  = var.ses_domain == "" ? 0 : 1
  domain = var.ses_domain
}

resource "aws_ses_email_identity" "my_email" {
  email = var.ses_email
}