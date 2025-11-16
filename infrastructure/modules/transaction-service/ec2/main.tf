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
    from_port = 8080
    to_port   = 8080
    protocol  = "tcp"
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

#Custom IAM Policy
resource "aws_iam_policy" "SFTP_S3ReadOnlyAccessPolicy" {
  name        = "SFTP_S3ReadOnlyAccessPolicy"
  description = "Allow read access to specific S3 objects"
  policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Effect = "Allow"
        Action = [
          "s3:GetObject"
        ]
        Resource = [
          "arn:aws:s3:::g4t2-sftp-service/.env",
          "arn:aws:s3:::g4t2-sftp-service/transactions.csv"
        ]
      }
    ]
  })
}
#Create Role
resource "aws_iam_role" "EC2_SFTP_Role" {
  name = "SFTP_S3Role_ReadOnlyAccess"

  assume_role_policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Effect = "Allow"
        Principal = {
          Service = "ec2.amazonaws.com"
        }
        Action = "sts:AssumeRole"
      }
    ]
  })
}
#Attach Policy to the role
resource "aws_iam_role_policy_attachment" "attachPolicy" {
  role       = aws_iam_role.EC2_SFTP_Role.name
  policy_arn = aws_iam_policy.SFTP_S3ReadOnlyAccessPolicy.arn
}
resource "aws_iam_instance_profile" "ec2_transSvc_profile" {
  name = "SFTP_S3Role_ReadOnlyAccess"
  role = aws_iam_role.EC2_SFTP_Role.name
}

resource "aws_autoscaling_group" "transaction_service" {
  name                      = "transaction-service-asg"
  desired_capacity          = 1
  min_size                  = 1
  max_size                  = 3
  vpc_zone_identifier       = [var.subnet_az1, var.subnet_az2]
  health_check_type         = "ELB"
  health_check_grace_period = 300
  target_group_arns         = [var.target_group_arn]

  launch_template {
    id      = aws_launch_template.transaction_service.id
    version = "$Latest"
  }

  tag {
    key                 = "Name"
    value               = "transaction-service"
    propagate_at_launch = true
  }
}

#Scaling Up (Custom because have more control to utilize the alarm)
resource "aws_autoscaling_policy" "scale_up" {
  name                   = "scale-up-policy"
  scaling_adjustment     = 1 # Add 1 instance
  adjustment_type        = "ChangeInCapacity"
  cooldown               = 300
  autoscaling_group_name = aws_autoscaling_group.transaction_service.name
}
#Scale Down Policy (Custom because have more control to utilize the alarm)
resource "aws_autoscaling_policy" "scale_down" {
  name                   = "scale-down-policy"
  scaling_adjustment     = -1 # Remove 1 instance
  adjustment_type        = "ChangeInCapacity"
  cooldown               = 300
  autoscaling_group_name = aws_autoscaling_group.transaction_service.name
}

# Multi EC2 Instance
resource "aws_launch_template" "transaction_service" {
  name_prefix   = "transaction-service-"
  image_id      = data.aws_ami.amazon_linux_2023.id
  instance_type = var.instance_type
  key_name      = "km-ec2-access"

  iam_instance_profile {
    name = aws_iam_instance_profile.ec2_transSvc_profile.name
  }

  network_interfaces {
    security_groups = [aws_security_group.transaction_sg.id]
    # associate_public_ip_address = true
  }

  # Userdata to install Docker and pull GHCR image
  user_data = base64encode(<<-EOF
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
      -e EVENTBRIDGE_API_KEY=${var.eventbridge_api_key} \
      -e SPRING_SECURITY_OAUTH2_RESOURCESERVER_JWT_ISSUER_URI=https://example.com \
      -e APP_AUTH_EXPECTED_AUDIENCE=mock-audience \
      ghcr.io/cs301-itsa/g4t2-transactions-service:latest
    EOF
  )
  tags = {
    Name = "transaction-service"
    #Environment = var.environment
  }
}