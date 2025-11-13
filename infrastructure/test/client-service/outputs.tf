output "client_service_public_url" {
  description = "Public URL of the Client Service EC2 instance"
  value       = "http://${module.client_service.ec2_public_dns}:8080"
}