# ============================================================
# PRIMARY DB SUBNET GROUP
# ============================================================

resource "aws_db_subnet_group" "primary" {
  name = "${var.project_name}-${var.environment}-primary-db-subnets"

  subnet_ids = [
    aws_subnet.primary_private_1.id,
    aws_subnet.primary_private_2.id
  ]

  tags = {
    Name = "${var.project_name}-${var.environment}-primary-db-subnets"
  }
}


# ============================================================
# DR DB SUBNET GROUP
# ============================================================

resource "aws_db_subnet_group" "dr" {
  provider = aws.dr

  name = "${var.project_name}-${var.environment}-dr-db-subnets"

  subnet_ids = [
    aws_subnet.dr_private_1.id,
    aws_subnet.dr_private_2.id
  ]

  tags = {
    Name = "${var.project_name}-${var.environment}-dr-db-subnets"
  }
}


# ============================================================
# PRIMARY RDS
# ============================================================

resource "aws_db_instance" "primary" {
  identifier = "${var.project_name}-${var.environment}-postgres"

  engine         = "postgres"
  instance_class = var.db_instance_class

  db_name  = var.db_name
  username = var.db_username
  port     = 5432

  manage_master_user_password = true

  allocated_storage     = 20
  max_allocated_storage = 30
  storage_type          = "gp3"

  storage_encrypted = true

  multi_az            = true
  publicly_accessible = false

  db_subnet_group_name = aws_db_subnet_group.primary.name

  vpc_security_group_ids = [
    aws_security_group.rds_primary.id
  ]

  backup_retention_period = 7

  auto_minor_version_upgrade = true

  deletion_protection = false
  skip_final_snapshot = true

  copy_tags_to_snapshot = true

  tags = {
    Name   = "${var.project_name}-${var.environment}-postgres"
    Backup = "true"
  }
}