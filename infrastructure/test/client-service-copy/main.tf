terraform {
  required_version = ">= 1.6.0"

  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = "~> 5.0"
    }
  }
}

provider "aws" {
  region = "ap-southeast-1"
}

resource "aws_iam_role" "client_service_ec2_role" {
  name = "client-service-ec2-role-prod"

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


############################
# VPC
############################

resource "aws_vpc" "main" {
  cidr_block           = "10.0.0.0/16"
  enable_dns_support   = true
  enable_dns_hostnames = true

  tags = {
    Name = "client-service-vpc"
  }
}

############################
# Internet Gateway (for public subnet)
############################

resource "aws_internet_gateway" "igw" {
  vpc_id = aws_vpc.main.id

  tags = {
    Name = "client-service-igw"
  }
}

############################
# Public Subnet(s)
############################

# You can keep it to one public subnet if you like; here are two for AZ spread.

data "aws_availability_zones" "available" {}

resource "aws_subnet" "public_a" {
  vpc_id                  = aws_vpc.main.id
  cidr_block              = "10.0.1.0/24"
  availability_zone       = data.aws_availability_zones.available.names[0]
  map_public_ip_on_launch = true

  tags = {
    Name = "client-public-a"
  }
}

resource "aws_subnet" "public_b" {
  vpc_id                  = aws_vpc.main.id
  cidr_block              = "10.0.2.0/24"
  availability_zone       = data.aws_availability_zones.available.names[1]
  map_public_ip_on_launch = true

  tags = {
    Name = "client-public-b"
  }
}

############################
# Public Route Table
############################

resource "aws_route_table" "public" {
  vpc_id = aws_vpc.main.id

  route {
    cidr_block = "0.0.0.0/0"
    gateway_id = aws_internet_gateway.igw.id
  }

  tags = {
    Name = "client-public-rt"
  }
}

resource "aws_route_table_association" "public_a" {
  subnet_id      = aws_subnet.public_a.id
  route_table_id = aws_route_table.public.id
}

resource "aws_route_table_association" "public_b" {
  subnet_id      = aws_subnet.public_b.id
  route_table_id = aws_route_table.public.id
}

############################
# Private Subnet(s)
############################

# RDS etc. will live here. No IGW route; only local inside VPC.

resource "aws_subnet" "private_a" {
  vpc_id            = aws_vpc.main.id
  cidr_block        = "10.0.101.0/24"
  availability_zone = data.aws_availability_zones.available.names[0]

  tags = {
    Name = "client-private-a"
  }
}

resource "aws_subnet" "private_b" {
  vpc_id            = aws_vpc.main.id
  cidr_block        = "10.0.102.0/24"
  availability_zone = data.aws_availability_zones.available.names[1]

  tags = {
    Name = "client-private-b"
  }
}

# (Optional) separate private route table; here it's just local routing, which is default.
resource "aws_route_table" "private" {
  vpc_id = aws_vpc.main.id

  tags = {
    Name = "client-private-rt"
  }
}

resource "aws_route_table_association" "private_a" {
  subnet_id      = aws_subnet.private_a.id
  route_table_id = aws_route_table.private.id
}

resource "aws_route_table_association" "private_b" {
  subnet_id      = aws_subnet.private_b.id
  route_table_id = aws_route_table.private.id
}

resource "aws_db_subnet_group" "rds_subnets" {
  name       = "client-service-rds-subnets"
   subnet_ids = [
    aws_subnet.private_a.id,
    aws_subnet.private_b.id
  ]
}

########################
# 2️⃣ Security Groups
########################

resource "aws_security_group" "ec2_sg" {
  name   = "client-service-ec2-sg"
  vpc_id = aws_vpc.main.id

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
  vpc_id = aws_vpc.main.id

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

data "aws_ami" "ubuntu" {
  most_recent = true
  owners      = ["099720109477"]
  filter {
    name   = "name"
    values = ["ubuntu/images/hvm-ssd/ubuntu-jammy-22.04-amd64-server-*"]
  }
}

locals {
  userdata = templatefile("${path.module}/userdata.sh",{
    aws_db_instance = aws_db_instance.postgres.address
  })
}

resource "aws_instance" "app" {
  ami                         = data.aws_ami.ubuntu.id
  instance_type               = "t3.micro"
  subnet_id                   = aws_subnet.public_a.id
  vpc_security_group_ids      = [aws_security_group.ec2_sg.id]
  associate_public_ip_address = true
  key_name                    = "client-service-key"

  iam_instance_profile = aws_iam_instance_profile.client_service_profile.name

  user_data = local.userdata

  tags = {
    Name = "g4t2-clients-service-ec2"
  }
}
