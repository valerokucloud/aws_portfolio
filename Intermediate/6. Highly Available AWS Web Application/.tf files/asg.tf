# ASG
resource "aws_autoscaling_group" "app" {
  name = "${var.project_name}-asg"

  min_size         = 2
  desired_capacity = 2
  max_size         = 4

  vpc_zone_identifier = [
    aws_subnet.private_a.id,
    aws_subnet.private_b.id
  ]

  target_group_arns = [
    aws_lb_target_group.app.arn
  ]

  enabled_metrics = [
    "GroupMinSize",
    "GroupMaxSize",
    "GroupDesiredCapacity",
    "GroupInServiceInstances",
    "GroupPendingInstances",
    "GroupTerminatingInstances",
    "GroupTotalInstances"
  ]

  metrics_granularity = "1Minute"

  health_check_type = "ELB"

  launch_template {
    id      = aws_launch_template.app.id
    version = "$Latest"
  }

  tag {
    key                 = "Name"
    value               = "${var.project_name}-instance"
    propagate_at_launch = true
  }
}

# AS policies (in/out scaling):
  resource "aws_autoscaling_policy" "scale_out" {
    name                   = "${var.project_name}-scale-out"
    autoscaling_group_name = aws_autoscaling_group.app.name

    adjustment_type    = "ChangeInCapacity"
    scaling_adjustment = 1
    cooldown           = 300 # Amount of time, in seconds, after a scaling activity completes and before the next scaling activity can start.
  }

  resource "aws_autoscaling_policy" "scale_in" {
    name                   = "${var.project_name}-scale-in"
    autoscaling_group_name = aws_autoscaling_group.app.name

    adjustment_type    = "ChangeInCapacity"
    scaling_adjustment = -1
    cooldown           = 300 # Amount of time, in seconds, after a scaling activity completes and before the next scaling activity can start.
}