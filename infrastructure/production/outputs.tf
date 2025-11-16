output "cognito_client_id" {
  value       = module.user-service.cognito_client_id
  description = "The ID of the Cognito user pool client"
}

output "user_pool_id" {
  value       = module.user-service.user_pool_id
  description = "The ID of the Cognito user pool"
}

output "frontend_url_localstack" {
  description = "The access URL for the static frontend via CloudFront/LocalStack."
  value       = module.frontend-s3.website_url
}

output "api_gateway_endpoint" {
  value = module.networking.api_gateway_endpoint
}