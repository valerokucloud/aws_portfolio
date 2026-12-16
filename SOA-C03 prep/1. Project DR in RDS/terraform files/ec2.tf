# ============================================================
# AMAZON LINUX 2023 AMI
# ============================================================

data "aws_ami" "amazon_linux" {
  most_recent = true
  owners      = ["amazon"]

  filter {
    name   = "name"
    values = ["al2023-ami-2023.*-x86_64"]
  }

  filter {
    name   = "architecture"
    values = ["x86_64"]
  }

  filter {
    name   = "virtualization-type"
    values = ["hvm"]
  }

  filter {
    name   = "root-device-type"
    values = ["ebs"]
  }
}


# ============================================================
# EC2 SECURITY GROUP
# ============================================================

resource "aws_security_group" "ec2" {
  name        = "${var.project_name}-${var.environment}-ec2-sg"
  description = "Security group for PostgreSQL test EC2"
  vpc_id      = aws_vpc.primary.id

  egress {
    description = "Allow outbound traffic"
    from_port   = 0
    to_port     = 0
    protocol    = "-1"
    cidr_blocks = ["0.0.0.0/0"
    ]
  }

  tags = {
    Name = "${var.project_name}-${var.environment}-ec2-sg"
  }
}


# ============================================================
# IAM ROLE FOR SYSTEMS MANAGER
# ============================================================

resource "aws_iam_role" "ec2_ssm" {
  name = "${var.project_name}-${var.environment}-ec2-ssm-role"

  assume_role_policy = jsonencode({
    Version = "2012-10-17"

    Statement = [
      {
        Effect = "Allow"

        Principal = {
          Service = "ec2.amazonaws.com"
        }

        Action = "sts:AssumeRole"
      }
    ]
  })

  tags = {
    Name = "${var.project_name}-${var.environment}-ec2-ssm-role"
  }
}


# ============================================================
# SSM IAM POLICY
# ============================================================

resource "aws_iam_role_policy_attachment" "ec2_ssm" {
  role       = aws_iam_role.ec2_ssm.name
  policy_arn = "arn:aws:iam::aws:policy/AmazonSSMManagedInstanceCore"
}


# ============================================================
# EC2 INSTANCE PROFILE
# ============================================================

resource "aws_iam_instance_profile" "ec2" {
  name = "${var.project_name}-${var.environment}-ec2-profile"
  role = aws_iam_role.ec2_ssm.name
}


# ============================================================
# EC2 INSTANCE - POSTGRESQL CLIENT
# ============================================================

resource "aws_instance" "postgres_client" {
  ami           = data.aws_ami.amazon_linux.id
  instance_type = "t3.micro"

  subnet_id = aws_subnet.primary_public_1.id

  associate_public_ip_address = true

  vpc_security_group_ids = [
    aws_security_group.ec2.id
  ]

  iam_instance_profile = aws_iam_instance_profile.ec2.name

  user_data = <<-EOF
    #!/bin/bash
    dnf install -y postgresql15
  EOF

  root_block_device {
    volume_size = 8
    volume_type = "gp3"
  }

  tags = {
    Name = "${var.project_name}-${var.environment}-postgres-client"
  }
}


# ============================================================
# AMAZON LINUX 2023 - DR
# ============================================================

data "aws_ami" "amazon_linux_dr" {
  provider    = aws.dr
  most_recent = true
  owners      = ["amazon"]

  filter {
    name   = "name"
    values = ["al2023-ami-2023.*-x86_64"]
  }

  filter {
    name   = "architecture"
    values = ["x86_64"]
  }

  filter {
    name   = "virtualization-type"
    values = ["hvm"]
  }

  filter {
    name   = "root-device-type"
    values = ["ebs"]
  }
}


# ============================================================
# EC2 POSTGRESQL CLIENT - DR
# ============================================================

resource "aws_instance" "postgres_client_dr" {
  provider = aws.dr

  ami           = data.aws_ami.amazon_linux_dr.id
  instance_type = "t3.micro"

  subnet_id = aws_subnet.dr_public_1.id

  associate_public_ip_address = true

  vpc_security_group_ids = [
    aws_security_group.ec2_dr.id
  ]

  iam_instance_profile = aws_iam_instance_profile.ec2.name

  user_data = <<-EOF
    #!/bin/bash
    dnf install -y postgresql15
  EOF

  root_block_device {
    volume_size = 8
    volume_type = "gp3"
  }

  tags = {
    Name = "${var.project_name}-${var.environment}-postgres-client-dr"
  }
}

# ============================================================
# ALLOW EC2 DR TO CONNECT TO RDS DR
# ============================================================

resource "aws_vpc_security_group_ingress_rule" "rds_dr_from_ec2" {
  provider = aws.dr

  security_group_id = aws_security_group.rds_dr.id

  referenced_security_group_id = aws_security_group.ec2_dr.id

  from_port   = 5432
  to_port     = 5432
  ip_protocol = "tcp"

  description = "PostgreSQL access from EC2 DR"
}