#output "ec2_security_group_id" {
#  description = "EC2 security group ID"
#  value       = aws_security_group.ec2_sg.id
#}

output "public_ip" {
  value = aws_instance.transaction_service.public_ip
}

output "instance_id" {
  value = aws_instance.transaction_service.id
}

#For RDS to use
#output "transaction_sg_id" {
#  value = aws_security_group.transaction_sg.id
#}

#FOR RDS
output "ec2_private_ip" {
  value = aws_instance.transaction_service.private_ip
}

output "transaction_sg_id" {
  value = aws_security_group.transaction_sg.id
}