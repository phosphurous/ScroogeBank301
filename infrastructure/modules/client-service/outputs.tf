output "rds_endpoint" {
  value = aws_db_instance.postgres.address
}

output "jdbc_url" {
  value = "jdbc:postgresql://${aws_db_instance.postgres.address}:5432/clientdb"
}