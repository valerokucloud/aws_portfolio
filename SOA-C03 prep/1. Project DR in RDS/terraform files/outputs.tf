# ============================================================
# GENERAL
# ============================================================

output "project_name" {
  value = var.project_name
}

output "environment" {
  value = var.environment
}

output "primary_region" {
  value = var.primary_region
}

output "dr_region" {
  value = var.dr_region
}


# ============================================================
# NETWORK - PRIMARY
# ============================================================

output "primary_vpc_id" {
  value = aws_vpc.primary.id
}

output "primary_private_subnet_ids" {
  value = [
    aws_subnet.primary_private_1.id,
    aws_subnet.primary_private_2.id
  ]
}

output "primary_public_subnet_ids" {
  value = [
    aws_subnet.primary_public_1.id,
    aws_subnet.primary_public_2.id
  ]
}


# ============================================================
# NETWORK - DR
# ============================================================

output "dr_vpc_id" {
  value = aws_vpc.dr.id
}

output "dr_private_subnet_ids" {
  value = [
    aws_subnet.dr_private_1.id,
    aws_subnet.dr_private_2.id
  ]
}

output "dr_public_subnet_ids" {
  value = [
    aws_subnet.dr_public_1.id,
    aws_subnet.dr_public_2.id
  ]
}


# ============================================================
# DB SUBNET GROUPS
# ============================================================

output "primary_db_subnet_group" {
  value = aws_db_subnet_group.primary.name
}

output "dr_db_subnet_group" {
  value = aws_db_subnet_group.dr.name
}


# ============================================================
# RDS
# ============================================================

output "rds_identifier" {
  value = aws_db_instance.primary.identifier
}

output "rds_endpoint" {
  value = aws_db_instance.primary.address
}

output "rds_port" {
  value = aws_db_instance.primary.port
}

output "rds_database_name" {
  value = aws_db_instance.primary.db_name
}

output "rds_username" {
  value = aws_db_instance.primary.username
}

output "rds_security_group_id" {
  value = aws_security_group.rds_primary.id
}

output "rds_master_secret_arn" {
  value     = aws_db_instance.primary.master_user_secret[0].secret_arn
  sensitive = true
}


# ============================================================
# KMS
# ============================================================

output "primary_kms_key_arn" {
  value = aws_kms_key.primary.arn
}

output "dr_kms_key_arn" {
  value = aws_kms_key.dr.arn
}


# ============================================================
# AWS BACKUP
# ============================================================

output "primary_backup_vault" {
  value = aws_backup_vault.primary.name
}

output "dr_backup_vault" {
  value = aws_backup_vault.dr.name
}

output "backup_role_arn" {
  value = aws_iam_role.backup.arn
}

output "backup_plan_id" {
  value = aws_backup_plan.rds.id
}

# ============================================================
# EC2 OUTPUTS
# ============================================================

output "ec2_instance_id" {
  value = aws_instance.postgres_client.id
}

output "ec2_public_ip" {
  value = aws_instance.postgres_client.public_ip
}

# ============================================================
# EC2 DR OUTPUTS
# ============================================================

output "ec2_dr_instance_id" {
  value = aws_instance.postgres_client_dr.id
}

output "ec2_dr_public_ip" {
  value = aws_instance.postgres_client_dr.public_ip
}