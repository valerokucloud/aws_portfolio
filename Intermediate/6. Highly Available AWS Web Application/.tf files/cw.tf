#### --------------------------------------- CW Alarms for ASG (in / out) ----------------------------------------------####

# CW Alarm - Scale out
  resource "aws_cloudwatch_metric_alarm" "cpu_high" {
    alarm_name          = "${var.project_name}-cpu-high"
    alarm_description   = "Scale out when CPu AVG > 70%"
    comparison_operator = "GreaterThanThreshold"

    evaluation_periods = 2  # Specifies how many consecutive periods the condition must be met for the alarm to change status.
    period             = 60 # Specifies how often CloudWatch collects and evaluates metric data.
    metric_name        = "CPUUtilization"
    namespace          = "AWS/EC2"
    statistic          = "Average"
    threshold          = 70

    dimensions = {
      AutoScalingGroupName = aws_autoscaling_group.app.name
    }

    alarm_actions = [
      aws_autoscaling_policy.scale_out.arn,
      aws_sns_topic.operations_alerts.arn
    ]
    ok_actions = [
      aws_sns_topic.operations_alerts.arn
    ]
}

# CW Alarm for ASG - Scale in
  resource "aws_cloudwatch_metric_alarm" "cpu_low" {
    alarm_name          = "${var.project_name}-cpu-low"
    alarm_description   = "Scale out when CPu < 30%"
    comparison_operator = "LessThanThreshold"

    evaluation_periods = 2  # Specifies how many consecutive periods the condition must be met for the alarm to change status.
    period             = 60 # Specifies how often CloudWatch collects and evaluates metric data.
    metric_name        = "CPUUtilization"
    namespace          = "AWS/EC2"
    statistic          = "Average"
    threshold          = 30

    dimensions = {
      AutoScalingGroupName = aws_autoscaling_group.app.name
    }

    alarm_actions = [
      aws_autoscaling_policy.scale_in.arn,
      aws_sns_topic.operations_alerts.arn
    ]
    ok_actions = [
      aws_sns_topic.operations_alerts.arn
    ]
}

# ASG - Fewer than 2 instances InService
  resource "aws_cloudwatch_metric_alarm" "asg_inservice_low" {
    alarm_name          = "${var.project_name}-asg-inservice-low"
    alarm_description   = "Detects fewer than two instances in service"
    comparison_operator = "LessThanThreshold"

    evaluation_periods = 1
    period             = 60
    metric_name        = "GroupInServiceInstances"
    namespace          = "AWS/AutoScaling"
    statistic          = "Minimum"
    threshold          = 2

    dimensions = {
      AutoScalingGroupName = aws_autoscaling_group.app.name
    }

    alarm_actions = [
      aws_sns_topic.operations_alerts.arn
    ]
    ok_actions = [
      aws_sns_topic.operations_alerts.arn
    ]

    treat_missing_data = "notBreaching"
}

# ASG - Desired capacity below 2
  resource "aws_cloudwatch_metric_alarm" "asg_desired_capacity_low" {
    alarm_name          = "${var.project_name}-asg-desired-capacity-low"
    alarm_description   = "Detects desired capacity below two instances"
    comparison_operator = "LessThanThreshold"

    evaluation_periods = 1
    period             = 60
    metric_name        = "GroupDesiredCapacity"
    namespace          = "AWS/AutoScaling"
    statistic          = "Minimum"
    threshold          = 2

    dimensions = {
      AutoScalingGroupName = aws_autoscaling_group.app.name
    }

    alarm_actions = [
      aws_autoscaling_policy.scale_out.arn,
      aws_sns_topic.operations_alerts.arn
    ]
    ok_actions = [
      aws_sns_topic.operations_alerts.arn
    ]

    treat_missing_data = "notBreaching"
}


#### --------------------------------------- CW Alarms for ALB ----------------------------------------------####

# CW metric alarm for ALB unhealthy hosts:
  resource "aws_cloudwatch_metric_alarm" "alb_unhealthy_hosts" {
    alarm_name          = "${var.project_name}-alb-unhealthy-hosts"
    alarm_description   = "Detects unhealthy targets in the ALB target group"
    comparison_operator = "GreaterThanThreshold"
    evaluation_periods  = 1
    metric_name         = "UnHealthyHostCount"
    namespace           = "AWS/ApplicationELB"
    period              = 60
    statistic           = "Maximum"
    threshold           = 0

    dimensions = {
      LoadBalancer = data.aws_lb.app.arn_suffix
      TargetGroup  = aws_lb_target_group.app.arn_suffix
    }

    alarm_actions = [
      aws_sns_topic.operations_alerts.arn
    ]

    ok_actions = [
      aws_sns_topic.operations_alerts.arn
    ]
}

# CW metric alarm for <2 targets are healthy
  resource "aws_cloudwatch_metric_alarm" "alb_unhealthy_hosts_low" {
    alarm_name          = "${var.project_name}-alb-unhealthy-hosts-low"
    alarm_description   = "Detects when fewer than two targets are healthy"
    comparison_operator = "LessThanThreshold"
    evaluation_periods  = 1
    metric_name         = "HealthyHostCount"
    namespace           = "AWS/ApplicationELB"
    period              = 60
    statistic           = "Minimum"
    threshold           = 2

    dimensions = {
      LoadBalancer = data.aws_lb.app.arn_suffix
      TargetGroup  = aws_lb_target_group.app.arn_suffix
    }

    alarm_actions = [
      aws_sns_topic.operations_alerts.arn
    ]

    ok_actions = [
      aws_sns_topic.operations_alerts.arn
    ]
}

# CW metric alarm for ALB target 5XX errors
  resource "aws_cloudwatch_metric_alarm" "alb_target_5xx" {
    alarm_name          = "${var.project_name}-alb-target-5xx"
    alarm_description   = "Detects HTTP 5XX errors returned by Application Targets"
    comparison_operator = "GreaterThanThreshold"
    evaluation_periods  = 1
    metric_name         = "HTTPCode_Target_5XX_Count"
    namespace           = "AWS/ApplicationELB"
    period              = 60
    statistic           = "Sum"
    threshold           = 0

    dimensions = {
      LoadBalancer = data.aws_lb.app.arn_suffix
      TargetGroup  = aws_lb_target_group.app.arn_suffix
    }

    alarm_actions = [
      aws_sns_topic.operations_alerts.arn
    ]

    ok_actions = [
      aws_sns_topic.operations_alerts.arn
    ]
}

# CW metric alarm for ALB 5XX errors
  resource "aws_cloudwatch_metric_alarm" "alb_5xx" {
    alarm_name          = "${var.project_name}-alb-5xx"
    alarm_description   = "Detects HTTP 5XX errors generated by the ALB"
    comparison_operator = "GreaterThanThreshold"
    evaluation_periods  = 1
    metric_name         = "HTTPCode_ELB_5XX_Count"
    namespace           = "AWS/ApplicationELB"
    period              = 60
    statistic           = "Sum"
    threshold           = 0

    dimensions = {
      LoadBalancer = data.aws_lb.app.arn_suffix
    }

    alarm_actions = [
      aws_sns_topic.operations_alerts.arn
    ]

    ok_actions = [
      aws_sns_topic.operations_alerts.arn
    ]
}

# CW metric alarm for ALB target response time
  resource "aws_cloudwatch_metric_alarm" "alb_target_response_time" {
    alarm_name          = "${var.project_name}-alb-target-response-time"
    alarm_description   = "Detects increased target response time"
    comparison_operator = "GreaterThanThreshold"
    evaluation_periods  = 1
    metric_name         = "TargetResponseTime"
    namespace           = "AWS/ApplicationELB"
    period              = 60
    statistic           = "Maximum"
    threshold           = 2

    dimensions = {
      LoadBalancer = data.aws_lb.app.arn_suffix
      TargetGroup  = aws_lb_target_group.app.arn_suffix
    }

    treat_missing_data = "notBreaching"

    alarm_actions = [
      aws_sns_topic.operations_alerts.arn
    ]

    ok_actions = [
      aws_sns_topic.operations_alerts.arn
    ]
}

# CW metric alarm for ALB rejected connections
  resource "aws_cloudwatch_metric_alarm" "alb_rejected_connections" {
    alarm_name          = "${var.project_name}-alb-rejected-connections"
    alarm_description   = "Detects connections rejected by the ALB"
    comparison_operator = "GreaterThanThreshold"
    evaluation_periods  = 1
    metric_name         = "RejectedConnectionCount"
    namespace           = "AWS/ApplicationELB"
    period              = 60
    statistic           = "Sum"
    threshold           = 0

    dimensions = {
      LoadBalancer = data.aws_lb.app.arn_suffix
    }

    alarm_actions = [
      aws_sns_topic.operations_alerts.arn
    ]

    ok_actions = [
      aws_sns_topic.operations_alerts.arn
    ]
}

# CW metric ALB active connections:
  resource "aws_cloudwatch_metric_alarm" "alb_active_connections_anomaly" {
    alarm_name        = "${var.project_name}-alb-active-connections-anomaly"
    alarm_description = "Detects anomalous ALB active connections"

    comparison_operator = "GreaterThanUpperThreshold"
    evaluation_periods  = 2
    threshold_metric_id = "ad1"

    metric_query {
      id          = "m1"
      return_data = true

      metric {
        metric_name = "ActiveConnectionCount"
        namespace   = "AWS/ApplicationELB"
        period      = 60
        stat        = "Sum"

        dimensions = {
          LoadBalancer = data.aws_lb.app.arn_suffix
        }
      }
    }

    metric_query {
      id          = "ad1"
      expression  = "ANOMALY_DETECTION_BAND(m1, 2)"
      label       = "ActiveConnectionCount anomaly band"
      return_data = true
    }

    alarm_actions = [
      aws_sns_topic.operations_alerts.arn
    ]
    ok_actions = [
      aws_sns_topic.operations_alerts.arn
    ]

    treat_missing_data = "notBreaching"
}



#### ---------------------------------------------- CW Alarms for EC2 host metrics ----------------------------------------------####

# CW log group for nginx access & nginx errors:
  resource "aws_cloudwatch_log_group" "nginx_access" {
    name              = "/aws-operations/nginx/access"
    retention_in_days = 7

    tags = {
      Name = "${var.project_name}-nginx-access"
    }
  }

  resource "aws_cloudwatch_log_group" "nginx_error" {
    name              = "/aws-operations/nginx/error"
    retention_in_days = 7

    tags = {
      Name = "${var.project_name}-nginx-error"
    }
}


# CW alarm - High memory usage
  resource "aws_cloudwatch_metric_alarm" "memory_high" {
    alarm_name        = "${var.project_name}-memory-high"
    alarm_description = "Detects high memory use on EC2 insts"

    comparison_operator = "GreaterThanThreshold"
    evaluation_periods  = 2
    period              = 60

    metric_name = "mem_used_percent"
    namespace   = "CWAgent"
    statistic   = "Average"
    threshold   = 80

    alarm_actions = [
      aws_autoscaling_policy.scale_out.arn,
      aws_sns_topic.operations_alerts.arn
    ]
    ok_actions = [
      aws_sns_topic.operations_alerts.arn
    ]
}

# EC2 Status check failed
  resource "aws_cloudwatch_metric_alarm" "status_check_failed" {
    alarm_name          = "${var.project_name}-status-check-failed"
    alarm_description   = "Detects EC2 Instance status check failures"
    comparison_operator = "GreaterThanThreshold"

    evaluation_periods = 1
    period             = 60
    metric_name        = "StatusCheckFailed"
    namespace          = "AWS/EC2"
    statistic          = "Maximum"
    threshold          = 0

    dimensions = {
      AutoScalingGroupName = aws_autoscaling_group.app.name
    }

    alarm_actions = [
      aws_sns_topic.operations_alerts.arn
    ]

    ok_actions = [
      aws_sns_topic.operations_alerts.arn
    ]

    treat_missing_data = "notBreaching" # Sets how this alarm is to handle missing data points
}

# EC2 network anomalies (in)
  resource "aws_cloudwatch_metric_alarm" "ec2_network_in_anomaly" {
    alarm_name        = "${var.project_name}-network-in-anomaly"
    alarm_description = "Detects anomalous EC2 inbound network traffic"

    comparison_operator = "GreaterThanUpperThreshold"
    evaluation_periods  = 1
    threshold_metric_id = "ad1"

    metric_query {
      id          = "m1"
      return_data = true

      metric {
        metric_name = "NetworkIn"
        namespace   = "AWS/EC2"
        period      = 60
        stat        = "Maximum"

        dimensions = {
          AutoScalingGroupName = aws_autoscaling_group.app.name
        }
      }
    }

    metric_query {
      id          = "ad1"
      expression  = "ANOMALY_DETECTION_BAND(m1, 2)"
      label       = "NetworkIn anomaly band"
      return_data = true
    }

    alarm_actions = [
      aws_sns_topic.operations_alerts.arn
    ]

    ok_actions = [
      aws_sns_topic.operations_alerts.arn
    ]

    treat_missing_data = "notBreaching"
}

# EC2 network anomalies (out)
  resource "aws_cloudwatch_metric_alarm" "ec2_network_out_anomaly" {
    alarm_name        = "${var.project_name}-network-out-anomaly"
    alarm_description = "Detects anomalous EC2 outbound network traffic"

    comparison_operator = "GreaterThanUpperThreshold"
    evaluation_periods  = 1
    threshold_metric_id = "ad1"
    treat_missing_data  = "notBreaching"

    metric_query {
      id          = "m1"
      return_data = true

      metric {
        metric_name = "NetworkOut"
        namespace   = "AWS/EC2"
        period      = 60
        stat        = "Maximum"

        dimensions = {
          AutoScalingGroupName = aws_autoscaling_group.app.name
        }
      }
    }

    metric_query {
      id          = "ad1"
      expression  = "ANOMALY_DETECTION_BAND(m1, 2)"
      label       = "NetworkOut anomaly band"
      return_data = true
    }

    alarm_actions = [
      aws_sns_topic.operations_alerts.arn
    ]

    ok_actions = [
      aws_sns_topic.operations_alerts.arn
    ]
}