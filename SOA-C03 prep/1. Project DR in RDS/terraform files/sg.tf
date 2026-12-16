    resource "aws_security_group" "rds_primary" {
        name        = "${var.project_name}-${var.environment}-rds-sg"
        description = "Security group for private PostgreSQL RDS"
        vpc_id      = aws_vpc.primary.id

        tags = {
            Name = "${var.project_name}-${var.environment}-rds-sg"
        }
    }

# ============================================================
# ALLOW EC2 TO CONNECT TO RDS
# ============================================================

resource "aws_vpc_security_group_ingress_rule" "rds_from_ec2" {
  security_group_id = aws_security_group.rds_primary.id

  referenced_security_group_id = aws_security_group.ec2.id

  from_port   = 5432
  to_port     = 5432
  ip_protocol = "tcp"

  description = "Allow PostgreSQL access from EC2"
}

# ============================================================
# DR RDS SECURITY GROUP
# ============================================================

resource "aws_security_group" "rds_dr" {
  provider = aws.dr

  name        = "${var.project_name}-${var.environment}-dr-rds-sg"
  description = "Security group for restored RDS in DR"
  vpc_id      = aws_vpc.dr.id

  tags = {
    Name = "${var.project_name}-${var.environment}-dr-rds-sg"
  }
}


# ============================================================
# EC2 DR SECURITY GROUP
# ============================================================

resource "aws_security_group" "ec2_dr" {
  provider = aws.dr

  name        = "${var.project_name}-${var.environment}-ec2-dr-sg"
  description = "Security group for PostgreSQL DR testing"
  vpc_id      = aws_vpc.dr.id

  egress {
    description = "Allow outbound traffic"
    from_port   = 0
    to_port     = 0
    protocol    = "-1"

    cidr_blocks = ["0.0.0.0/0"]
  }

  tags = {
    Name = "${var.project_name}-${var.environment}-ec2-dr-sg"
  }
}