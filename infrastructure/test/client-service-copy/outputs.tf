output "client_service_public_url" {
  description = "Public URL of the Client Service EC2 instance"
  value       = "http://${aws_instance.app.public_dns}:8080"
}

output "jdbc_url" {
  value = "jdbc:postgresql://${aws_db_instance.postgres.address}:5432/clientdb"
}