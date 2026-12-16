# ============================================================
# PRIMARY BACKUP VAULT
# ============================================================

    resource "aws_backup_vault" "primary" {
        name        = "${var.project_name}-${var.environment}-primary-vault"
        kms_key_arn = aws_kms_key.primary.arn

        tags = {
            Name = "${var.project_name}-${var.environment}-primary-vault"
        }
    }


# ============================================================
# DR BACKUP VAULT
# ============================================================

    resource "aws_backup_vault" "dr" {
        provider = aws.dr

        name        = "${var.project_name}-${var.environment}-dr-vault"
        kms_key_arn = aws_kms_key.dr.arn

        tags = {
            Name = "${var.project_name}-${var.environment}-dr-vault"
        }
    }


# ============================================================
# BACKUP PERMISSIONS
# ============================================================

    resource "aws_iam_role_policy_attachment" "backup" {
        role = aws_iam_role.backup.name
        policy_arn = "arn:aws:iam::aws:policy/service-role/AWSBackupServiceRolePolicyForBackup"
    }


# ============================================================
# RESTORE PERMISSIONS
# ============================================================

    resource "aws_iam_role_policy_attachment" "restore" {
        role = aws_iam_role.backup.name
        policy_arn = "arn:aws:iam::aws:policy/service-role/AWSBackupServiceRolePolicyForRestores"
    }


# ============================================================
# RDS BACKUP PLAN
# ============================================================

    resource "aws_backup_plan" "rds" {
        name = "${var.project_name}-${var.environment}-rds-backup-plan"

        rule {
            rule_name         = "daily-rds-backup"
            target_vault_name = aws_backup_vault.primary.name

            schedule = "cron(0 2 * * ? *)"

            start_window      = 60
            completion_window = 180

            lifecycle {
            delete_after = 35
            }

            copy_action {
            destination_vault_arn = aws_backup_vault.dr.arn

            lifecycle {
                delete_after = 35
            }
            }
        }

        tags = {
            Name = "${var.project_name}-${var.environment}-rds-backup-plan"
        }
    }


# ============================================================
# RDS BACKUP SELECTION
# ============================================================

    resource "aws_backup_selection" "rds" {
        name = "${var.project_name}-${var.environment}-rds-selection"

        iam_role_arn = aws_iam_role.backup.arn
        plan_id      = aws_backup_plan.rds.id

        selection_tag {
            type  = "STRINGEQUALS"
            key   = "Backup"
            value = "true"
        }
    }