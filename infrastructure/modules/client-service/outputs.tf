output "ec2_public_ip1" {
  value = aws_instance.app_az1.public_ip
}

output "ec2_public_ip2" {
  value = aws_instance.app_az2.public_ip
}

output "rds_endpoint" {
  value = aws_db_instance.postgres.address
}

output "jdbc_url" {
  value = "jdbc:postgresql://${aws_db_instance.postgres.address}:5432/clientdb"
}