resource "aws_iam_role" "client_service_ec2_role" {
  name = "client-service-ec2-role"

  assume_role_policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Effect = "Allow"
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
    ]
  })
}


resource "aws_iam_instance_profile" "client_service_profile" {
  name = "client-service-instance-profile"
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
    description = "App HTTP (8080)"
    from_port   = 8080
    to_port     = 8080
    protocol    = "tcp"
    cidr_blocks = ["0.0.0.0/0"]
  }

  ingress {
    description = "Allow ALB"
    from_port   = 8080
    to_port     = 8080
    protocol    = "tcp"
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
  name       = "client-service-rds-subnets"
  subnet_ids = var.private_subnet_ids   # VPC module's private subnets
}

resource "aws_db_instance" "postgres" {
  identifier             = "client-service-postgres"
  engine                 = "postgres"
  engine_version         = "15"
  instance_class         = "db.t3.micro"
  allocated_storage      = 20
  storage_type           = "gp3"

  db_name                = "clientdb"
  username               = "clientuser"
  password               = "clientpass"

  vpc_security_group_ids = [aws_security_group.rds_sg.id]
  db_subnet_group_name   = aws_db_subnet_group.rds_subnets.name
  publicly_accessible    = false          # stays private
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

resource "aws_instance" "app_az1" {
  ami                         = data.aws_ami.ubuntu.id
  instance_type               = "t3.micro"
  subnet_id                   = var.public_subnet_ids[0]
  vpc_security_group_ids      = [aws_security_group.ec2_sg.id]
  associate_public_ip_address = true
  key_name                    = "client-service-key"

  iam_instance_profile = aws_iam_instance_profile.client_service_profile.name

  user_data = <<-EOF
    #!/bin/bash
    set -e

    # Install Docker & AWS CLI
    apt-get update -y
    apt-get install -y ca-certificates curl awscli docker.io

    systemctl enable docker
    systemctl start docker
    usermod -aG docker ubuntu || true

    # Fetch .env from S3 (uses instance role credentials)
    aws s3 cp s3://client-service-environment-variables/.env /home/ubuntu/.env
    chown ubuntu:ubuntu /home/ubuntu/.env

    # Load env vars (GITHUB_USER, GITHUB_PAT)
    set -a
    source /home/ubuntu/.env
    set +a

    # Login to GHCR
    echo "$GITHUB_PAT" | docker login ghcr.io -u "$GITHUB_USER" --password-stdin

    # Pull image
    docker pull ghcr.io/cs301-itsa/g4t2-clients-service:latest

    # Ensure idempotency
    docker rm -f clients-service || true

    # Run container
    docker run -d --name clients-service -p 8080:8080 \
      -e DB_URL=jdbc:postgresql://${aws_db_instance.postgres.address}:5432/clientdb \
      -e DB_USER=$DB_USER \
      -e DB_PASS=$DB_PASS \
      ghcr.io/cs301-itsa/g4t2-clients-service:latest

    echo "Client service container started" > /var/log/client-service-init.log
    EOF

  tags = {
    Name = "g4t2-clients-service-ec2"
  }
}

resource "aws_instance" "app_az2" {
  ami                         = data.aws_ami.ubuntu.id
  instance_type               = "t3.micro"
  subnet_id                   = var.public_subnet_ids[1]
  vpc_security_group_ids      = [aws_security_group.ec2_sg.id]
  associate_public_ip_address = true
  key_name                    = "client-service-key"

  iam_instance_profile = aws_iam_instance_profile.client_service_profile.name

  user_data = <<-EOF
    #!/bin/bash
    set -e

    # Install Docker & AWS CLI
    apt-get update -y
    apt-get install -y ca-certificates curl awscli docker.io

    systemctl enable docker
    systemctl start docker
    usermod -aG docker ubuntu || true

    # Fetch .env from S3 (uses instance role credentials)
    aws s3 cp s3://client-service-environment-variables/.env /home/ubuntu/.env
    chown ubuntu:ubuntu /home/ubuntu/.env

    # Load env vars (GITHUB_USER, GITHUB_PAT)
    set -a
    source /home/ubuntu/.env
    set +a

    # Login to GHCR
    echo "$GITHUB_PAT" | docker login ghcr.io -u "$GITHUB_USER" --password-stdin

    # Pull image
    docker pull ghcr.io/cs301-itsa/g4t2-clients-service:latest

    # Ensure idempotency
    docker rm -f clients-service || true

    # Run container
    docker run -d --name clients-service -p 8080:8080 \
      -e DB_URL=jdbc:postgresql://${aws_db_instance.postgres.address}:5432/clientdb \
      -e DB_USER=$DB_USER \
      -e DB_PASS=$DB_PASS \
      ghcr.io/cs301-itsa/g4t2-clients-service:latest

    echo "Client service container started" > /var/log/client-service-init.log
    EOF

  tags = {
    Name = "g4t2-clients-service-ec2"
  }
}

resource "aws_lb_target_group_attachment" "attach_az1" {
  target_group_arn = var.target_group_arn
  target_id        = aws_instance.app_az1.id
  port             = 8080
}

resource "aws_lb_target_group_attachment" "attach_az2" {
  target_group_arn = var.target_group_arn
  target_id        = aws_instance.app_az2.id
  port             = 8080 
}


# locals {
#   userdata = templatefile("./userdata.sh",{})
# }

# resource "aws_launch_template" "user_service" {
#   name_prefix   = "user-service-"
#   key_name = "ec2-access"
#   image_id      = data.aws_ami.ubuntu.id
#   instance_type = "t3.micro"
#   vpc_security_group_ids = [aws_security_group.ec2_sg.id]
#   iam_instance_profile {
#     name = aws_iam_instance_profile.client_service_profile.name
#   }
#   user_data = base64encode(local.userdata)
# }

# resource "aws_autoscaling_group" "user_service" {
#   name                      = "user-service-asg"
#   max_size                  = 2
#   min_size                  = 1
#   desired_capacity          = 1
#   launch_template {
#     id      = aws_launch_template.user_service.id
#     version = "$Latest"
#   }

#   vpc_zone_identifier = var.public_subnet_ids
#   target_group_arns = [var.target_group_arn]

#   # Optional health checks & termination policies
#   health_check_type         = "EC2"
#   health_check_grace_period = 300
#   force_delete              = true

#   tag {
#     key                 = "Name"
#     value               = "client-service"
#     propagate_at_launch = true
#   }

# # plus your other tags

# }