# ============================================================
# PRINCIPAL KMS KEY
# ============================================================

    resource "aws_kms_key" "primary" {
        description             = "KMS key for RDS backups in primary region"
        deletion_window_in_days = 7
        enable_key_rotation     = true

        tags = {
            Name = "${var.project_name}-${var.environment}-primary-kms"
        }
    }

    resource "aws_kms_alias" "primary" {
        name          = "alias/${var.project_name}-${var.environment}-primary"
        target_key_id = aws_kms_key.primary.key_id
    }


# ============================================================
# DR KMS KEY
# ============================================================

    resource "aws_kms_key" "dr" {
        provider = aws.dr
        description             = "KMS key for RDS backups in DR region"
        deletion_window_in_days = 7
        enable_key_rotation     = true

        tags = {
            Name = "${var.project_name}-${var.environment}-dr-kms"
        }
    }

    resource "aws_kms_alias" "dr" {
        provider = aws.dr
        name          = "alias/${var.project_name}-${var.environment}-dr"
        target_key_id = aws_kms_key.dr.key_id
    }