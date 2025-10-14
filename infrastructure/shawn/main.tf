########################
# Variables
########################
variable "ami_id" {
  description = "Use an AMI from 'awslocal ec2 describe-images' (docker-backed)"
  type        = string
}

########################
# SSH Key
########################
resource "tls_private_key" "ssh" {
  algorithm = "RSA"
  rsa_bits  = 4096
}

resource "aws_key_pair" "demo" {
  key_name   = "demo-key"
  public_key = tls_private_key.ssh.public_key_openssh
}

resource "local_file" "ssh_private_key" {
  filename = "${path.module}/demo_key"
  content  = tls_private_key.ssh.private_key_pem
}

########################
# Security Group
########################
resource "aws_security_group" "ec2_sg" {
  name        = "ec2-demo-sg"
  description = "Allow SSH(22) and Web(8080)"

  ingress {
    from_port   = 22
    to_port     = 22
    protocol    = "tcp"
    cidr_blocks = ["0.0.0.0/0"]
  }

  ingress {
    from_port   = 8080
    to_port     = 8080
    protocol    = "tcp"
    cidr_blocks = ["0.0.0.0/0"]
  }

  egress {
    from_port   = 0
    to_port     = 0
    protocol    = "-1"
    cidr_blocks = ["0.0.0.0/0"]
  }
}

########################
# EC2 Instance
########################
resource "aws_instance" "vm" {
  ami                    = var.ami_id
  instance_type          = "t3.micro"
  key_name               = aws_key_pair.demo.key_name
  vpc_security_group_ids = [aws_security_group.ec2_sg.id]

  user_data = <<-EOF
    #!/bin/bash
    set -e
    mkdir -p /var/www
    echo "Hello from LocalStack EC2!" > /var/www/index.html
    nohup python3 -m http.server 8080 --directory /var/www >/tmp/web.log 2>&1 &
  EOF

  tags = {
    Name = "ls-ec2-demo"
  }
}

########################
# Outputs
########################
output "ec2_instance_id" {
  value = aws_instance.vm.id
}

output "ssh_key_path" {
  value = local_file.ssh_private_key.filename
}