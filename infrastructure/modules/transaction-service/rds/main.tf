# Get default VPC
data "aws_vpc" "default" {
  default = true
}

# RDS Security Group
resource "aws_security_group" "rds_sg" {
  name        = "transaction-rds-sg"
  description = "SG for RDS PostgreSQL"
  vpc_id      = data.aws_vpc.default.id

  ingress {
    from_port       = 5432
    to_port         = 5432
    protocol        = "tcp"
    #security_groups = [var.ec2_security_group_id] # Allow from EC2 SG
    cidr_blocks     = ["0.0.0.0/0"]
    #cidr_blocks      = ["${var.ec2_private_ip}/32"]
  }

  egress {
    from_port   = 0
    to_port     = 0
    protocol    = "-1"
    cidr_blocks = ["0.0.0.0/0"]
  }
}

# Get default subnets in default VPC
data "aws_subnets" "default" {
  filter {
    name   = "vpc-id"
    values = [data.aws_vpc.default.id]
  }
}

# RDS Subnet Group using default subnets
resource "aws_db_subnet_group" "transaction_db" {
  name       = "transaction-db-subnet-group"
  subnet_ids = data.aws_subnets.default.ids

  tags = {
    Name = "transaction-db-subnet-group"
  }
}

# RDS Instance
resource "aws_db_instance" "postgres" {
  identifier              = "transaction-db"
  engine                  = "postgres"
  engine_version          = "15.14"
  instance_class          = "db.t3.micro"
  allocated_storage       = 20
  db_name                 = "transactionsdb"
  username                = var.db_username
  password                = var.db_password
  port                    = 5432
  publicly_accessible     = true
  multi_az                = false
  backup_retention_period = 7
  skip_final_snapshot     = true

  db_subnet_group_name   = aws_db_subnet_group.transaction_db.name
  vpc_security_group_ids = [aws_security_group.rds_sg.id]

  tags = {
    Name        = "transaction-db"
  }
}