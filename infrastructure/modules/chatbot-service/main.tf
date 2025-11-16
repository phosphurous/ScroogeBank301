# Security group
resource "aws_security_group" "chatbot_sg" {
  name        = "chatbot-sg"
  description = "Allow HTTP and SSH"
  vpc_id      = var.vpc_id

  ingress {
    description     = "Allow HTTP traffic from ALB"
    from_port       = 8080
    to_port         = 8080
    protocol        = "tcp"
    security_groups = [var.alb_sg_id]
  }

  egress {
    from_port   = 0
    to_port     = 0
    protocol    = "-1"
    cidr_blocks = ["0.0.0.0/0"]
  }
}

resource "aws_iam_role" "chatbot_ec2_role" {
  name = "ChatbotServiceEC2S3ReadRoleProd-${var.env}" # This is the name your profile expects
  assume_role_policy = jsonencode({
    Version = "2012-10-17"
    Statement = [{
      Action    = "sts:AssumeRole"
      Effect    = "Allow"
      Principal = { Service = "ec2.amazonaws.com" }
    }]
  })
}

# 2. CREATE THE POLICY (the "permission slip")
resource "aws_iam_role_policy" "s3_read_policy" {
  name = "ChatbotS3ReadAccessPolicy"
  role = aws_iam_role.chatbot_ec2_role.id
  policy = jsonencode({
    Version = "2012-10-17"
    Statement = [{
      Action   = ["s3:GetObject"]
      Effect   = "Allow"
      Resource = "arn:aws:s3:::chatbot-service-environment-variables/.env"
    }]
  })
}

resource "aws_iam_instance_profile" "chatbot_ec2_profile" {
  name = "ChatbotEC2InstanceProfileProd-${var.env}"
  role = "ChatbotServiceEC2S3ReadRoleProd"
}

locals {
  userdata = templatefile("${path.module}/userdata.sh", {
    frontend_domain        = var.frontend_domain
    backend_service_domain = var.backend_service_domain
  })
}

resource "aws_launch_template" "chatbot_service" {
  name_prefix   = "chatbot-service-"
  key_name      = "chatbot-key"
  image_id      = var.ami
  instance_type = var.instance_type

  vpc_security_group_ids = [aws_security_group.chatbot_sg.id]
  iam_instance_profile {
    name = aws_iam_instance_profile.chatbot_ec2_profile.name
  }
  user_data = base64encode(local.userdata)
  tags      = var.tags
}

resource "aws_autoscaling_group" "chatbot_asg" {
  name             = "chatbot-service-asg-${var.env}"
  max_size         = 3
  min_size         = 2
  desired_capacity = 2
  launch_template {
    id      = aws_launch_template.chatbot_service.id
    version = "$Latest"
  }

  vpc_zone_identifier = [var.subnet_az1, var.subnet_az2]
  target_group_arns   = [var.target_group_arn]

  health_check_type         = "ELB"
  health_check_grace_period = 300
  force_delete              = true
  wait_for_capacity_timeout = "0"

  tag {
    key                 = "Name"
    value               = "chatbot-service"
    propagate_at_launch = true
  }
}

# Scale-up policy (triggered by high CPU alarm)
resource "aws_autoscaling_policy" "chatbot_scale_up" {
  name                   = "chatbot-service-scale-up"
  autoscaling_group_name = aws_autoscaling_group.chatbot_asg.name
  adjustment_type        = "ChangeInCapacity"
  scaling_adjustment     = 1   # add 1 instance
  cooldown               = 300 # 5 minutes
}

# Scale-down policy (triggered by low CPU alarm)
resource "aws_autoscaling_policy" "chatbot_scale_down" {
  name                   = "chatbot-service-scale-down"
  autoscaling_group_name = aws_autoscaling_group.chatbot_asg.name
  adjustment_type        = "ChangeInCapacity"
  scaling_adjustment     = -1  # remove 1 instance
  cooldown               = 300 # 5 minutes
}