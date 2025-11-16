output "users_tg_arn" {
  value = aws_lb_target_group.users_tg.arn
}

output "clients_tg_arn" {
  value = aws_lb_target_group.clients_tg.arn
}

output "clients_tg_arn_suffix" {
  value = aws_lb_target_group.clients_tg.arn_suffix
}

output "transactions_tg_arn" {
  value = aws_lb_target_group.transactions_tg.arn
}

output "chatbot_tg_arn" {
  value = aws_lb_target_group.chatbot_tg.arn
}

output "logging_tg_arn" {
  value = aws_lb_target_group.logging_tg.arn
}

output "alb_sg_id" {
  value = aws_security_group.alb_sg.id
}

# Output to point frontend to
output "alb_dns_name" {
  description = "DNS name of the Application Load Balancer"
  value       = aws_lb.alb.dns_name
}

output "alb_arn" {
  description = "arn of alb"
  value       = aws_lb.alb.arn
}

output "alb_arn_suffix" {
  value = aws_lb.alb.arn_suffix
}

output "api_gateway_endpoint" {
  value       = aws_apigatewayv2_api.http_api.api_endpoint
  description = "HTTPS endpoint from API Gateway"
}

output "api_gateway_stage_arn" {
  value       = aws_apigatewayv2_stage.default.arn
  description = "api gateway stage arn"
}