# RDS Security Group
resource "aws_security_group" "rds_sg" {
  name        = "logging-rds-sg"
  description = "SG for RDS PostgreSQL"
  vpc_id      = var.vpc_id

  ingress {
    from_port   = 5432
    to_port     = 5432
    protocol    = "tcp"
    cidr_blocks = ["10.0.0.0/16"]
  }

  egress {
    from_port   = 0
    to_port     = 0
    protocol    = "-1"
    cidr_blocks = ["0.0.0.0/0"]
  }
}


# RDS Subnet Group using default subnets
resource "aws_db_subnet_group" "logging_db" {
  name       = "logging-db-subnet-group-${var.environment}"
  subnet_ids = [var.subnet_az1, var.subnet_az2]

  tags = {
    Name = "logging-db-subnet-group"
  }
}

# RDS Instance
resource "aws_db_instance" "postgres" {
  identifier              = "logging-db-${var.environment}"
  engine                  = "postgres"
  engine_version          = "15.14"
  instance_class          = "db.t3.micro"
  allocated_storage       = 20
  db_name                 = "logging_db"
  username                = var.logging_db_username
  password                = var.logging_db_password
  port                    = 5432
  publicly_accessible     = false
  multi_az                = false
  backup_retention_period = 7
  skip_final_snapshot     = true

  db_subnet_group_name   = aws_db_subnet_group.logging_db.name
  vpc_security_group_ids = [aws_security_group.rds_sg.id]

  tags = {
    Name = "logging-db"
  }
}