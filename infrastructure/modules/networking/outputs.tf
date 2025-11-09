output "users_tg_arn" {
  value = aws_lb_target_group.users_tg.arn
}

output "transactions_tg_arn" {
  value = aws_lb_target_group.transactions_tg.arn
}

output "alb_sg_id" {
  value = aws_security_group.alb_sg.id
}

output "api_gateway_endpoint" {
  value       = aws_apigatewayv2_api.http_api.api_endpoint
  description = "HTTPS endpoint from API Gateway"
}