# Get latest Amazon Linux 2023 AMI
data "aws_ami" "amazon_linux_2023" {
  most_recent = true
  owners      = ["amazon"]

  filter {
    name   = "name"
    values = ["al2023-ami-*-x86_64"]
  }

  filter {
    name   = "virtualization-type"
    values = ["hvm"]
  }
}

variable "vpc_id" {
  description = "VPC ID for the transaction service"
  type        = string
}

resource "aws_security_group" "transaction_sg" {
  name        = "transaction-service-sg"
  description = "Transaction service SecGroup"
  vpc_id      = var.vpc_id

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
    #cidr_blocks = ["0.0.0.0/0"]
    security_groups = [var.alb_sg_id]
  }

  egress {
    from_port   = 0
    to_port     = 0
    protocol    = "-1"
    cidr_blocks = ["0.0.0.0/0"]
  }
}

resource "aws_iam_role" "ec2_role" {
  name = "SFTP_S3Role_ReadOnlyAccess"
  assume_role_policy = jsonencode({
    Version = "2012-10-17",
    Statement = [
      {
        Effect = "Allow",
        Principal = { Service = "ec2.amazonaws.com" },
        Action = "sts:AssumeRole"
      }
    ]
  })
}

resource "aws_iam_role_policy" "s3_readonly" {
  name = "S3ReadOnlyForSftp"
  role = aws_iam_role.ec2_role.id
  policy = jsonencode({
    Version = "2012-10-17",
    Statement = [
      {
        Effect = "Allow",
        Action = ["s3:GetObject", "s3:ListBucket"],
        Resource = [
          "arn:aws:s3:::g4t2-sftp-service",
          "arn:aws:s3:::g4t2-sftp-service/*"
        ]
      }
    ]
  })
}

resource "aws_iam_instance_profile" "ec2_profile" {
  name = "SFTP_S3Role_ReadOnlyAccess"
  role = aws_iam_role.ec2_role.name
}

# Single EC2 Instance
resource "aws_instance" "transaction_service" {
  #to have EC2 access S3
  iam_instance_profile   = aws_iam_instance_profile.ec2_profile.name
  ami                    = data.aws_ami.amazon_linux_2023.id
  instance_type          = var.instance_type
  vpc_security_group_ids = [aws_security_group.transaction_sg.id]
  subnet_id              = var.subnet_az1

  key_name = "km-ec2-access"
  #associate_public_ip_address = true

  # Userdata to install Docker and pull GHCR image
  user_data = <<-EOF
    #!/bin/bash
    yum update -y
    yum install -y docker

    systemctl start docker
    systemctl enable docker

    sleep 5
    # Create network
    docker network create app-network

    # Create SFTP directories
    mkdir -p /sftp-data/upload
    chmod 755 /sftp-data
    chmod 777 /sftp-data/upload

    # Pull .env from S3
    aws s3 cp s3://g4t2-sftp-service/.env /tmp/.env
    source /tmp/.env

    #Pull Trans.csv from S3
    aws s3 cp s3://g4t2-sftp-service/transactions.csv /sftp-data/upload/transactions.csv

    sudo chown -R 1000:1000 /sftp-data
    sudo chmod -R 755 /sftp-data

    # Start SFTP container
    docker run -d \
      --name sftp-server \
      --network app-network \
      -p 2222:22 \
      -e SFTP_USERS=demo:sftpPassword:1000:1000 \
      -v /sftp-data:/home/demo \
      atmoz/sftp
    
    sleep 10

    # Login to GHCR
    echo "${var.github_token}" | docker login ghcr.io -u "${var.github_username}" --password-stdin

    sleep 30

    # Pull and run your image
    docker run -d \
      --name transaction-service \
      --network app-network \
      -p 8080:8080 \
      --env-file /tmp/.env \
      -e SPRING_DATASOURCE_URL=jdbc:postgresql://${var.db_host}:${var.db_port}/${var.db_name} \
      -e SPRING_DATASOURCE_USERNAME=${var.db_username} \
      -e SPRING_DATASOURCE_PASSWORD=${var.db_password} \
      -e SPRING_JPA_HIBERNATE_DDL_AUTO=create \
      -e SPRING_JPA_PROPERTIES_HIBERNATE_DIALECT=org.hibernate.dialect.PostgreSQLDialect \
      ghcr.io/cs301-itsa/g4t2-transactions-service:latest
    EOF

  tags = {
    Name        = "transaction-service"
    #Environment = var.environment
  }

  root_block_device {
    volume_size = 8
    volume_type = "gp3"
  }
}