output "cognito_client_id" {
  value       = module.cognito.cognito_client_id
  description = "The ID of the Cognito user pool client"
}

output "user_pool_id" {
  value       = module.cognito.user_pool_id
  description = "The ID of the Cognito user pool"
}
