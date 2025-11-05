output "email_identity_arn" {
  description = "ARN of the SES email identity"
  value       = aws_ses_email_identity.my_email.arn
}

output "domain_identity_arn" {
  description = "ARN of the SES domain identity"
  value       = try(aws_ses_domain_identity.my_domain[0].arn, null)
}