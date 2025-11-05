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

#output "rds_sg_id" {
#  description = "RDS security group ID"
#  value       = module.rds.rds_sg_id
#}