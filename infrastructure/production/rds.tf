resource "aws_db_instance" "postgres" {
  identifier             = "transaction-db"
  engine                 = "postgres"
  engine_version         = "15.4"
  instance_class         = "db.t3.micro"
  allocated_storage      = 20
  db_name                = "transactionsdb"
  username               = "postgresadmin"
  password               = "DemoStrongPassword123!"
  port                   = 5432

  publicly_accessible    = true
  multi_az               = false
  backup_retention_period = 7

  skip_final_snapshot = true 

  tags = {
    Name = "transaction-db"
  }
}