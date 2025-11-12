# Get instance IPs from ASG
data "aws_instances" "transaction_service" {
  filter {
    name   = "tag:Name"
    values = ["transaction-service"]
  }

  filter {
    name   = "instance-state-name"
    values = ["running"]
  }

  depends_on = [aws_autoscaling_group.transaction_service]
}

output "public_ip" {
  value = length(data.aws_instances.transaction_service.public_ips) > 0 ? data.aws_instances.transaction_service.public_ips[0] : null
}

output "instance_id" {
  value = length(data.aws_instances.transaction_service.ids) > 0 ? data.aws_instances.transaction_service.ids[0] : null
}

# FOR RDS
output "ec2_private_ip" {
  value = length(data.aws_instances.transaction_service.private_ips) > 0 ? data.aws_instances.transaction_service.private_ips[0] : null
}

output "transaction_sg_id" {
  value = aws_security_group.transaction_sg.id
}
