output "db_endpoint" {
  description = "RDS instance endpoint"
  value       = aws_db_instance.postgres.address
}

output "db_address" {
  value = aws_db_instance.postgres.address
}

output "db_name" {
  description = "RDS database name"
  value       = aws_db_instance.postgres.db_name
}

output "db_port" {
  value = aws_db_instance.postgres.port
}

output "db_username" {
  description = "RDS database username"
  value       = aws_db_instance.postgres.username
  sensitive   = true
}

#output "rds_sg_id" {
#  description = "RDS security group ID"
#  value       = aws_security_group.rds_sg.id
#}
