# ALB definition:
  resource "aws_alb" "main" {
    name               = "${var.project_name}-alb"
    internal           = false
    load_balancer_type = "application"

    security_groups = [
      aws_security_group.alb.id
    ]
    # Where:
      subnets = [
        aws_subnet.public_a.id,
        aws_subnet.public_b.id
      ]
    # Logs
      access_logs {
        bucket  = aws_s3_bucket.evidence.id
        prefix  = "alb/access-logs"
        enabled = true
      }

    tags = {
      Name = "${var.project_name}-alb"
    }
  }

# Target Group
  resource "aws_lb_target_group" "app" {
    name     = "${var.project_name}-tg"
    port     = "80"
    protocol = "HTTP"
    vpc_id   = aws_vpc.main.id

    health_check {
      enabled             = true
      path                = "/"
      protocol            = "HTTP"
      port                = "traffic-port"
      healthy_threshold   = 2
      unhealthy_threshold = 2
      timeout             = 5
      interval            = 30
      matcher             = "200"
    }
  }

# HTTP Listener
  resource "aws_lb_listener" "http" {
    load_balancer_arn = aws_alb.main.arn
    port              = "80"
    protocol          = "HTTP"

    default_action {
      type             = "forward"
      target_group_arn = aws_lb_target_group.app.arn
    }
  }

# ALB listener ARN sufix declaration ():
  data "aws_lb" "app" {
    arn = aws_lb_listener.http.load_balancer_arn
  }
