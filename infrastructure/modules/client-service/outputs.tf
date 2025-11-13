output "ec2_public_ip" {
  value = aws_instance.app.public_ip
}

output "rds_endpoint" {
  value = aws_db_instance.postgres.address
}

output "jdbc_url" {
  value = "jdbc:postgresql://${aws_db_instance.postgres.address}:5432/clientdb"
}

output "ec2_public_dns" {
  description = "Public DNS of the client service EC2 instance"
  value       = aws_instance.app.public_dns
}
