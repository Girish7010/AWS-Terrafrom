resource "random_password" "db" {
  length           = 20
  special          = true
  override_special = "!#%^*-_=+" # RDS rejects / @ " and spaces
}

locals {
  db_password = coalesce(var.db_password, random_password.db.result)
}

resource "aws_db_subnet_group" "db" {
  count      = var.enable_rds ? 1 : 0
  name       = "${local.name}-db-subnets"
  subnet_ids = aws_subnet.private[*].id

  tags = { Name = "${local.name}-db-subnets" }
}

resource "aws_db_instance" "db" {
  count = var.enable_rds ? 1 : 0

  identifier            = "${local.name}-db"
  engine                = "mysql"
  engine_version        = "8.0"
  instance_class        = var.db_instance_class
  allocated_storage     = 20
  max_allocated_storage = 100
  storage_encrypted     = true

  db_name  = var.db_name
  username = var.db_user
  password = local.db_password

  db_subnet_group_name   = aws_db_subnet_group.db[0].name
  vpc_security_group_ids = [aws_security_group.rds.id]
  publicly_accessible    = false
  multi_az               = false

  # Dev-friendly settings: easy to destroy. Change for production.
  skip_final_snapshot = true
  deletion_protection = false
  apply_immediately   = true

  tags = { Name = "${local.name}-db" }
}
