# ========================
# Outputs (reference child module outputs)
# ========================
output "db_endpoint" {
  description = "RDS instance endpoint"
  value       = module.rds.db_endpoint 
}

output "db_name" {
  description = "RDS database name"
  value       = module.rds.db_name
}

output "db_username" {
  description = "RDS database username"
  value       = module.rds.db_username
  sensitive   = true
}

output "ec2_private_ip" {
  value = module.ec2.ec2_private_ip
}

output "instance_id" {
  value = module.ec2.instance_id 
}

output "instance_public_ip" {
  value = module.ec2.public_ip
}

output "instance_private_ip" {
  value = module.ec2.ec2_private_ip
}

output "transaction_sg_id" {
  value = module.ec2.transaction_sg_id
}

output "asg_name" {
  value = module.ec2.asg_name
}

output "scale_up_policy_arn" {
  value = module.ec2.scale_up_policy_arn
}

output "scale_down_policy_arn" {
  value = module.ec2.scale_down_policy_arn
}