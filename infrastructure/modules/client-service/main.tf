resource "aws_iam_role" "client_service_ec2_role" {
  name = "client-service-ec2-role-${var.environment}"

  assume_role_policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Effect    = "Allow"
        Principal = { Service = "ec2.amazonaws.com" }
        Action    = "sts:AssumeRole"
      }
    ]
  })
}

resource "aws_iam_role_policy" "client_service_policy" {
  name = "client_service_policy"
  role = aws_iam_role.client_service_ec2_role.id

  policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      # Allow reading the .env file from S3
      {
        Effect : "Allow",
        Action : [
          "s3:GetObject"
        ],
        Resource : "arn:aws:s3:::client-service-environment-variables/.env"
      },

      # Allow full RDS access (read/write/modify/delete)
      {
        Effect : "Allow",
        Action : "rds:*",
        Resource : "*"
      }
      ,
      # Allow publishing messages to SQS for logging/events
      {
        Effect : "Allow",
        Action : [
          "sqs:SendMessage",
          "sqs:GetQueueUrl",
          "sqs:GetQueueAttributes"
        ],
        Resource : var.sqs_queue_arn != "" ? var.sqs_queue_arn : "*"
      },
      # Allow sending email via SES
      {
        Effect : "Allow",
        Action : [
          "ses:SendEmail",
          "ses:SendRawEmail"
        ],
        Resource : "*"
      }
    ]
  })
}

resource "aws_iam_role_policy_attachment" "cw_agent_attach" {
  role       = aws_iam_role.client_service_ec2_role.name
  policy_arn = "arn:aws:iam::aws:policy/CloudWatchAgentServerPolicy"
}

resource "aws_iam_instance_profile" "client_service_profile" {
  name = "client-service-instance-profile-${var.environment}"
  role = aws_iam_role.client_service_ec2_role.name
}


########################
# 2️⃣ Security Groups
########################

resource "aws_security_group" "ec2_sg" {
  name   = "client-service-ec2-sg"
  vpc_id = var.vpc_id

  ingress {
    description = "SSH"
    from_port   = 22
    to_port     = 22
    protocol    = "tcp"
    cidr_blocks = ["0.0.0.0/0"]
  }

  ingress {
    description     = "Allow ALB"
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

  tags = { Name = "client-service-ec2-sg" }
}

resource "aws_security_group" "rds_sg" {
  name   = "client-service-rds-sg"
  vpc_id = var.vpc_id

  ingress {
    description     = "Postgres from EC2 only"
    from_port       = 5432
    to_port         = 5432
    protocol        = "tcp"
    security_groups = [aws_security_group.ec2_sg.id]
  }

  egress {
    from_port   = 0
    to_port     = 0
    protocol    = "-1"
    cidr_blocks = ["0.0.0.0/0"]
  }

  tags = { Name = "client-service-rds-sg" }
}

########################
# 3️⃣ RDS (PostgreSQL)
########################

resource "aws_db_subnet_group" "rds_subnets" {
  name       = "client-service-rds-subnets-${var.environment}"
  subnet_ids = var.private_subnet_ids # VPC module's private subnets
}

resource "aws_db_instance" "postgres" {
  identifier        = "client-service-postgres-${var.environment}"
  engine            = "postgres"
  engine_version    = "15"
  instance_class    = "db.t3.micro"
  allocated_storage = 20
  storage_type      = "gp3"

  db_name  = "clientdb"
  username = var.clientdb_username
  password = var.clientdb_password

  vpc_security_group_ids = [aws_security_group.rds_sg.id]
  db_subnet_group_name   = aws_db_subnet_group.rds_subnets.name
  publicly_accessible    = false # stays private
  skip_final_snapshot    = true

  tags = { Name = "client-service-postgres" }
}

########################
# 4️⃣ EC2 Instance
########################

data "aws_ami" "ubuntu" {
  most_recent = true
  owners      = ["099720109477"]
  filter {
    name   = "name"
    values = ["ubuntu/images/hvm-ssd/ubuntu-jammy-22.04-amd64-server-*"]
  }
}

locals {
  userdata = templatefile("${path.module}/userdata.sh", {
    aws_db_instance         = aws_db_instance.postgres.address,
    DB_USER                 = var.clientdb_username,
    DB_PASS                 = var.clientdb_password,
    cloudwatch_agent_config = "${path.module}/cloudwatch-agent-config.json",
    # Optional wiring from Terraform: inject SQS queue URL and SES sender into the instance .env
    sqs_queue_url    = var.sqs_queue_url,
    ses_sender_email = var.ses_sender_email,
    # Also provide uppercase keys so literal ${SQS_QUEUE_URL} placeholders in the template
    # are satisfied by templatefile() (avoids templatefile errors).
    SQS_QUEUE_URL    = var.sqs_queue_url,
    SES_SENDER_EMAIL = var.ses_sender_email,
    # ARN used only for IAM scoping (passed for completeness)
    SQS_QUEUE_ARN = var.sqs_queue_arn,
    AWS_REGION    = var.region
    API_GATEWAY_ENDPOINT = var.api_gateway_endpoint
    AWS_ACCESS_KEY_ID = var.client_service_access_key
    AWS_SECRET_ACCESS_KEY = var.client_service_secret_key
  })
}

resource "aws_launch_template" "client_service" {
  name_prefix            = "client-service-"
  key_name               = "ec2-access"
  image_id               = data.aws_ami.ubuntu.id
  instance_type          = "t3.micro"
  vpc_security_group_ids = [aws_security_group.ec2_sg.id]
  iam_instance_profile {
    name = aws_iam_instance_profile.client_service_profile.name
  }
  user_data = base64encode(local.userdata)
}

resource "aws_autoscaling_group" "client_service_asg" {
  name             = "client-service-asg-${var.environment}"
  max_size         = 3
  min_size         = 1
  desired_capacity = 1
  launch_template {
    id      = aws_launch_template.client_service.id
    version = "$Latest"
  }

  vpc_zone_identifier = var.private_subnet_ids
  target_group_arns   = [var.target_group_arn]

  # Optional health checks & termination policies
  health_check_type         = "ELB"
  health_check_grace_period = 300
  force_delete              = true
  wait_for_capacity_timeout = "0"

  tag {
    key                 = "Name"
    value               = "client-service"
    propagate_at_launch = true
  }

  # plus your other tags

}

# Scale-up policy (triggered by high CPU alarm)
resource "aws_autoscaling_policy" "client_scale_up" {
  name                   = "client-service-scale-up-${var.environment}"
  autoscaling_group_name = aws_autoscaling_group.client_service_asg.name
  adjustment_type        = "ChangeInCapacity"
  scaling_adjustment     = 1   # add 1 instance
  cooldown               = 300 # 5 minutes
}

# Scale-down policy (triggered by low CPU alarm)
resource "aws_autoscaling_policy" "client_scale_down" {
  name                   = "client-service-scale-down-${var.environment}"
  autoscaling_group_name = aws_autoscaling_group.client_service_asg.name
  adjustment_type        = "ChangeInCapacity"
  scaling_adjustment     = -1  # remove 1 instance
  cooldown               = 300 # 5 minutes
}

resource "aws_cloudwatch_dashboard" "cpu_and_requests" {
  dashboard_name = "client-cpu-and-requests-${var.environment}"

  dashboard_body = templatefile("${path.module}/dashboard.json", {
    alb_arn_suffix = var.alb_arn_suffix
    tg_arn_suffix  = var.clients_tg_arn_suffix
    asg_name       = aws_autoscaling_group.client_service_asg.name
    region         = var.region
  })
}
