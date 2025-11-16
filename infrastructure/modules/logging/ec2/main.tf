resource "aws_iam_role" "logging_role" {
  name = "logging-service-role"

  assume_role_policy = jsonencode({
    Version = "2012-10-17"
    Statement = [{
      Action = "sts:AssumeRole"
      Effect = "Allow"
      Principal = {
        Service = "ec2.amazonaws.com"
      }
    }]
  })
}

resource "aws_iam_role_policy" "logging_policy" {
  name = "logging-policy"
  role = aws_iam_role.logging_role.id

  policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Effect = "Allow"
        Action = [
          "sqs:ReceiveMessage",
          "sqs:DeleteMessage",
          "sqs:GetQueueAttributes",
          "sqs:GetQueueUrl"
        ]
        Resource = var.queue_arn
      },
      {
        Effect = "Allow"
        Action = [
          "logs:CreateLogGroup",
          "logs:CreateLogStream",
          "logs:PutLogEvents"
        ]
        Resource = "*"
      }
    ]
  })
}

resource "aws_iam_instance_profile" "logging_profile" {
  name = "logging-instance-profile"
  role = aws_iam_role.logging_role.name
}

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
  description = "VPC ID for the logging service"
  type        = string
}

resource "aws_security_group" "logging_sg" {
  name        = "logging-service-sg"
  description = "logging service SecGroup"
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


resource "aws_autoscaling_group" "logging_service" {
  name                      = "logging-service-asg"
  desired_capacity          = 1
  min_size                  = 1
  max_size                  = 3
  vpc_zone_identifier       = [var.subnet_az1, var.subnet_az2]
  health_check_type         = "EC2"
  health_check_grace_period = 300
  target_group_arns         = [var.target_group_arn]

  launch_template {
    id      = aws_launch_template.logging_service.id
    version = "$Latest"
  }

  tag {
    key                 = "Name"
    value               = "logging-service"
    propagate_at_launch = true
  }
}

#Scaling Up (Custom because have more control to utilize the alarm)
resource "aws_autoscaling_policy" "scale_up" {
  name                   = "scale-up-policy"
  scaling_adjustment     = 1 # Add 1 instance
  adjustment_type        = "ChangeInCapacity"
  cooldown               = 300
  autoscaling_group_name = aws_autoscaling_group.logging_service.name
}
#Scale Down Policy (Custom because have more control to utilize the alarm)
resource "aws_autoscaling_policy" "scale_down" {
  name                   = "scale-down-policy"
  scaling_adjustment     = -1 # Remove 1 instance
  adjustment_type        = "ChangeInCapacity"
  cooldown               = 300
  autoscaling_group_name = aws_autoscaling_group.logging_service.name
}

# Multi EC2 Instance
resource "aws_launch_template" "logging_service" {
  name_prefix   = "logging-service-"
  image_id      = "ami-0827b3068f1548bf6"
  instance_type = var.instance_type
  key_name      = "ec2-access"

  iam_instance_profile {
    name = aws_iam_instance_profile.logging_profile.name
  }

  network_interfaces {
    security_groups             = [aws_security_group.logging_sg.id]
    # associate_public_ip_address = true
  }

  # Userdata to install Docker and pull GHCR image
  user_data = base64encode(<<-EOF
    #!/bin/bash
    set -xe  # log commands & exit on first error

    # --- Ubuntu 22.04: install Docker ---
    apt update -y
    apt install -y docker.io

    systemctl enable --now docker

    sleep 5

    # Create network (ignore error if it already exists)
    docker network create app-network || true

    # Login to GHCR
    echo "${var.github_token}" | docker login ghcr.io -u "${var.github_username}" --password-stdin

    # Persist AWS + SQS configuration for the container runtime
    cat <<'ENVEOF' >/tmp/.env
    SQS_QUEUE_URL=${var.sqs_queue_url}
    AWS_REGION=${var.region}
    ENVEOF

    # Pull and run your image
    docker run -d \
      --name logging-service \
      --network app-network \
      -p 8080:8080 \
      --env-file /tmp/.env \
      -e SPRING_DATASOURCE_URL=jdbc:postgresql://${var.db_host}:${var.db_port}/${var.db_name} \
      -e SPRING_DATASOURCE_USERNAME=${var.logging_db_username} \
      -e SPRING_DATASOURCE_PASSWORD=${var.logging_db_password} \
      -e SPRING_JPA_HIBERNATE_DDL_AUTO=create \
      -e SPRING_JPA_PROPERTIES_HIBERNATE_DIALECT=org.hibernate.dialect.PostgreSQLDialect \
      ghcr.io/cs301-itsa/g4t2-logging-service:latest
    EOF
  )

  tags = {
    Name = "logging-service"
    #Environment = var.environment
  }
}