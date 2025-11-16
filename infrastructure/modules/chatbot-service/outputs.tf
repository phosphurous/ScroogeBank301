output "asg_name" {
  description = "The name of the chatbot ASG"
  value       = aws_autoscaling_group.chatbot_asg.name
}

output "scale_up_policy_arn" {
  description = "ARN for the scale-up policy"
  value       = aws_autoscaling_policy.chatbot_scale_up.arn
}

output "scale_down_policy_arn" {
  description = "ARN for the scale-down policy"
  value       = aws_autoscaling_policy.chatbot_scale_down.arn
}