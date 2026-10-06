# EC2 Launch template definition:
  resource "aws_launch_template" "app" {
    name_prefix   = "${var.project_name}-template-definition"
    image_id      = var.ami_id
    instance_type = var.instance_type

    monitoring {
      enabled = true # Enabled Monitoring (monitoring datapoints every 60s)
    }

    vpc_security_group_ids = [
      aws_security_group.ec2.id
    ]

    iam_instance_profile {
      name = aws_iam_instance_profile.ec2_ssm.name
    }

    user_data = base64encode(<<-EOF
        #!/bin/bash

        dnf update -y
        dnf install -y nginx amazon-cloudwatch-agent

        systemctl enable nginx
        systemctl start nginx

        echo "<h1>${var.project_name}</h1>" > /usr/share/nginx/html/index.html

        cat <<'CWCONFIG' > /opt/aws/amazon-cloudwatch-agent/etc/amazon-cloudwatch-agent.json
        {
          "metrics": {
            "append_dimensions": {
              "ImageId": "$${aws:ImageId}",
              "InstanceId": "$${aws:InstanceId}",
              "InstanceType": "$${aws:InstanceType}",
              "AutoScalingGroupName": "$${aws:AutoScalingGroupName}"
            },

            "metrics_collected": {
              "mem": {
                "measurement": [
                  "mem_used_percent"
                ],
                "metrics_collection_interval": 60
              }
            }
          },

          "logs": {
            "logs_collected": {
              "files": {
                "collect_list": [
                  {
                    "file_path": "/var/log/nginx/access.log",
                    "log_group_name": "/aws-operations/nginx/access",
                    "log_stream_name": "{instance_id}",
                    "timezone": "UTC"
                  },
                  {
                    "file_path": "/var/log/nginx/error.log",
                    "log_group_name": "/aws-operations/nginx/error",
                    "log_stream_name": "{instance_id}",
                    "timezone": "UTC"
                  }
                ]
              }
            }
          }
        }
        CWCONFIG

        /opt/aws/amazon-cloudwatch-agent/bin/amazon-cloudwatch-agent-ctl \
          -a fetch-config \
          -m ec2 \
          -c file:/opt/aws/amazon-cloudwatch-agent/etc/amazon-cloudwatch-agent.json \
          -s

        systemctl enable amazon-cloudwatch-agent

      EOF
    )

    tag_specifications {
      resource_type = "instance"

      tags = {
        Name = "${var.project_name}-instance"
      }
    }
}