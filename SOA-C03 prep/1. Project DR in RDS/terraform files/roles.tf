# ============================================================
# AWS BACKUP IAM ROLE + ATTACHMENT
# ============================================================

    resource "aws_iam_role" "backup" {
        name = "${var.project_name}-${var.environment}-backup-role"

        assume_role_policy = jsonencode({
            Version = "2012-10-17"

            Statement = [
            {
                Effect = "Allow"

                Principal = {
                Service = "backup.amazonaws.com"
                }

                Action = "sts:AssumeRole"
            }
            ]
        })

        tags = {
            Name = "${var.project_name}-${var.environment}-backup-role"
        }
    }

