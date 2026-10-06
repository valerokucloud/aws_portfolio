# ALB SG:
  resource "aws_security_group" "alb" {
    name        = "${var.project_name}-alb-sg"
    description = "SG for ALB"
    vpc_id      = aws_vpc.main.id

    ingress {
      description = "HTTP for Internet"
      from_port   = 80
      to_port     = 80
      protocol    = "tcp"
      cidr_blocks = ["0.0.0.0/0"]
    }

    ingress {
      description = "HTTPS for Internet"
      from_port   = 443
      to_port     = 443
      protocol    = "tcp"
      cidr_blocks = ["0.0.0.0/0"]
    }

    egress {
      description = "Allow outbound traffic"
      from_port   = 0
      to_port     = 0
      protocol    = "-1" # ALL protocols
      cidr_blocks = ["0.0.0.0/0"]
    }

    tags = {
      Name = "${var.project_name}-alb-sg"
    }
}

# EC2 SG:
  resource "aws_security_group" "ec2" {
    name        = "${var.project_name}-ec2-sg"
    description = "SG for Application EC2 instances"
    vpc_id      = aws_vpc.main.id

    ingress {
      description     = "HTTP from ALB"
      from_port       = 80
      to_port         = 80
      protocol        = "tcp"
      security_groups = [aws_security_group.alb.id]
    }

    egress {
      description = "Allow outbound traffic"
      from_port   = 0
      to_port     = 0
      protocol    = "-1" # ALL protocols
      cidr_blocks = ["0.0.0.0/0"]
    }

    tags = {
      Name = "${var.project_name}-ec2-sg"
    }
}