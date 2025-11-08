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

resource "aws_instance" "app" {
  ami                         = data.aws_ami.ubuntu.id
  instance_type               = "t3.micro"
  subnet_id                   = var.public_subnet_ids[0]  # public subnet from VPC module
  vpc_security_group_ids      = [aws_security_group.ec2_sg.id]
  associate_public_ip_address = true
  key_name                    = "client-service-key"

  user_data = <<-EOF
    #!/bin/bash
    apt update -y
    apt install -y postgresql-client
    echo "Hello from EC2, RDS endpoint is: ${aws_db_instance.postgres.address}" > /home/ubuntu/info.txt
  EOF

  tags = { Name = "client-service-ec2" }
}