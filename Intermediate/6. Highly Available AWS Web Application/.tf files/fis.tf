# FIS (Fault Injection Simulator) template definition:
  data "aws_region" "current" {}

# CPU stress template definition:
  resource "aws_fis_experiment_template" "cpu_stress" {
    description = "CPU stress test for AWS Operations Platform"

    role_arn = aws_iam_role.fis.arn

    stop_condition {
      source = "none"
    }

    action {
      name      = "cpu-stress"
      action_id = "aws:ssm:send-command"

      parameter {
        key   = "documentArn"
        value = "arn:aws:ssm:${data.aws_region.current.region}::document/AWSFIS-Run-CPU-Stress"
      }

      parameter {
        key = "documentParameters"
        value = jsonencode({
          DurationSeconds     = "120" # Doc. duration = 2 min
          InstallDependencies = "True"
          CPU                 = "100" # Stress level
        })
      }

      parameter {
        key   = "duration"
        value = "PT2M" # Command duration = 2 min
      }

      target {
        key   = "Instances"
        value = "ec2_target"
      }
    }

    target {
      name           = "ec2_target"
      resource_type  = "aws:ec2:instance"
      selection_mode = "ALL" # All instances

      resource_tag {
        key   = "Name"
        value = "${var.project_name}-instance"
      }
    }

    log_configuration {
      log_schema_version = 2

      s3_configuration {
        bucket_name = aws_s3_bucket.evidence.bucket
        prefix      = "fis-experiments/cpu-stress"
      }
    }

    tags = {
      Name = "${var.project_name}-fis-cpu-stress"
    }
}


# FIS memory use template.
# ! FIS memory stress targets allocation, not an exact CloudWatch 100% usage.
  resource "aws_fis_experiment_template" "memory_stress" {
    description = "Memory stress test for AWS Operations Platform"

    role_arn = aws_iam_role.fis.arn

    stop_condition {
      source = "none"
    }

    action {
      name      = "memory-stress"
      action_id = "aws:ssm:send-command"

      parameter {
        key   = "documentArn"
        value = "arn:aws:ssm:${data.aws_region.current.region}::document/AWSFIS-Run-Memory-Stress"
      }

      parameter {
        key = "documentParameters"
        value = jsonencode({
          DurationSeconds     = "300"
          InstallDependencies = "True"
          Percent             = "100"
          Workers             = "1"
        })
      }

      parameter {
        key   = "duration"
        value = "PT5M"
      }

      target {
        key   = "Instances"
        value = "ec2_target"
      }
    }

    target {
      name           = "ec2_target"
      resource_type  = "aws:ec2:instance"
      selection_mode = "COUNT(1)"

      resource_tag {
        key   = "Name"
        value = "${var.project_name}-instance"
      }
    }

    log_configuration {
      log_schema_version = 2

      s3_configuration {
        bucket_name = aws_s3_bucket.evidence.bucket
        prefix      = "fis-experiments/memory-stress"
      }
    }

    tags = {
      Name = "${var.project_name}-fis-memory-stress"
    }
}

# Terminate instance (watch ASG reaction):
  resource "aws_fis_experiment_template" "terminate_instance" {
    description = "Terminate one EC2 instance and validate ASG recovery"
    role_arn    = aws_iam_role.fis.arn

    stop_condition {
      source = "none"
    }

    target {
      name           = "ec2_instance"
      resource_type  = "aws:ec2:instance"
      selection_mode = "COUNT(1)"

      resource_tag {
        key   = "Name"
        value = "${var.project_name}-instance"
      }
    }

    action {
      name      = "terminate-instance"
      action_id = "aws:ec2:terminate-instances"

      target {
        key   = "Instances"
        value = "ec2_instance"
      }
    }

    log_configuration {
      log_schema_version = 2

      s3_configuration {
        bucket_name = aws_s3_bucket.evidence.bucket
        prefix      = "fis-experiments/terminate-instance"
      }
    }

    tags = {
      Name = "${var.project_name}-fis-terminate"
    }
}

# Add network latency via FIS:
  resource "aws_fis_experiment_template" "network_latency" {
    description = "Inject network latency into one EC2 instance"
    role_arn    = aws_iam_role.fis.arn

    stop_condition {
      source = "none"
    }

    target {
      name           = "ec2_instance"
      resource_type  = "aws:ec2:instance"
      selection_mode = "ALL"

      resource_tag {
        key   = "Name"
        value = "${var.project_name}-instance"
      }
    }

    action {
      name      = "network-latency"
      action_id = "aws:ssm:send-command"

      # Latency dependencies to apply it...
      parameter {
        key   = "documentArn"
        value = "arn:aws:ssm:${data.aws_region.current.region}::document/AWSFIS-Run-Network-Latency"
      }

      parameter {
        key = "documentParameters"
        value = jsonencode({
          Interface           = "ens5"
          DurationSeconds     = "300"   # For 5 min
          DelayMilliseconds   = "10000" # Add 10s latency
          InstallDependencies = "True"
        })
      }

      parameter {
        key   = "duration"
        value = "PT5M"
      }

      target {
        key   = "Instances"
        value = "ec2_instance"
      }
    }

    log_configuration {
      log_schema_version = 2

      s3_configuration {
        bucket_name = aws_s3_bucket.evidence.bucket
        prefix      = "fis-experiments/network-latency"
      }
    }

    tags = {
      Name = "${var.project_name}-fis-network-latency"
    }
}

# EC2 stop
  resource "aws_fis_experiment_template" "stop_instance" {
    description = "Stop one EC2 instance and validate ASG recovery"
    role_arn    = aws_iam_role.fis.arn

    stop_condition {
      source = "none"
    }

    target {
      name           = "ec2_instance"
      resource_type  = "aws:ec2:instance"
      selection_mode = "COUNT(1)"

      resource_tag {
        key   = "Name"
        value = "${var.project_name}-instance"
      }
    }

    action {
      name      = "stop-instance"
      action_id = "aws:ec2:stop-instances"

      parameter {
        key   = "startInstancesAfterDuration"
        value = "PT2M"
      }

      target {
        key   = "Instances"
        value = "ec2_instance"
      }
    }

    log_configuration {
      log_schema_version = 2

      s3_configuration {
        bucket_name = aws_s3_bucket.evidence.bucket
        prefix      = "fis-experiments/stop-instance"
      }
    }

    tags = {
      Name = "${var.project_name}-fis-stop"
    }
}

# Network packet loss:
  resource "aws_fis_experiment_template" "network_packet_loss" {
    description = "Inject network packet loss into one EC2 instance"
    role_arn    = aws_iam_role.fis.arn

    stop_condition {
      source = "none"
    }

    target {
      name           = "ec2_instance"
      resource_type  = "aws:ec2:instance"
      selection_mode = "COUNT(1)"

      resource_tag {
        key   = "Name"
        value = "${var.project_name}-instance"
      }
    }

    action {
      name      = "network-packet-loss"
      action_id = "aws:ssm:send-command"

      parameter {
        key   = "documentArn"
        value = "arn:aws:ssm:${data.aws_region.current.region}::document/AWSFIS-Run-Network-Packet-Loss"
      }

      parameter {
        key = "documentParameters"

        value = jsonencode({
          Interface           = "ens5"
          LossPercent         = "80"
          DurationSeconds     = "120"
          InstallDependencies = "True"
        })
      }


      parameter {
        key   = "duration"
        value = "PT2M"
      }

      target {
        key   = "Instances"
        value = "ec2_instance"
      }
    }

    log_configuration {
      log_schema_version = 2

      s3_configuration {
        bucket_name = aws_s3_bucket.evidence.bucket
        prefix      = "fis-experiments/network-packet-loss"
      }
    }

    tags = {
      Name = "${var.project_name}-fis-network-packet-loss"
    }
}