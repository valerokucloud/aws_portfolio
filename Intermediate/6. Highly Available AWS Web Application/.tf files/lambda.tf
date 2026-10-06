# Lambda package
data "archive_file" "evidence_lambda" {
  type        = "zip"
  output_path = "${path.module}/evidence_lambda.zip"

  source {
    content = <<EOF
import json
import os
import boto3
from datetime import datetime, timezone

s3 = boto3.client("s3")

BUCKET = os.environ["EVIDENCE_BUCKET"]


def lambda_handler(event, context):
    for record in event["Records"]:

        message_raw = record["Sns"]["Message"]

        try:
            message = json.loads(message_raw)
        except json.JSONDecodeError:
            message = {
                "AlarmName": "SNS-TEST",
                "NewStateValue": "ALARM",
                "NewStateReason": message_raw,
                "StateChangeTime": datetime.now(timezone.utc).isoformat(),
                "Region": os.environ.get("AWS_REGION"),
                "AWSAccountId": context.invoked_function_arn.split(":")[4]
            }

        alarm_name = message.get(
            "AlarmName",
            "unknown-alarm"
        )

        state = message.get(
            "NewStateValue",
            "UNKNOWN"
        )

        timestamp = datetime.now(
            timezone.utc
        ).strftime("%Y-%m-%dT%H-%M-%SZ")

        safe_alarm = alarm_name.replace("/", "-")

        key = f"fis/{safe_alarm}/{timestamp}.json"

        evidence = {
            "alarm_name": alarm_name,
            "state": state,
            "reason": message.get("NewStateReason"),
            "timestamp": message.get("StateChangeTime"),
            "region": message.get("Region"),
            "account_id": message.get("AWSAccountId"),
            "source": "CloudWatch Alarm via SNS",
            "raw_event": message
        }

        s3.put_object(
            Bucket=BUCKET,
            Key=key,
            Body=json.dumps(
                evidence,
                indent=2
            ),
            ContentType="application/json"
        )

    return {
        "statusCode": 200
    }
EOF

    filename = "lambda_function.py"
  }
}

# Lambda function (evidence):
    resource "aws_lambda_function" "evidence" {
    function_name = "${var.project_name}-evidence"
    role          = aws_iam_role.evidence_lambda.arn

    filename         = data.archive_file.evidence_lambda.output_path
    source_code_hash = data.archive_file.evidence_lambda.output_base64sha256

    handler = "lambda_function.lambda_handler"
    runtime = "python3.12"

    environment {
        variables = {
        EVIDENCE_BUCKET = aws_s3_bucket.evidence.bucket
        }
    }
}

# Allow SNS to invoke Lambda
    resource "aws_lambda_permission" "sns" {
    statement_id  = "AllowExecutionFromSNS"
    action        = "lambda:InvokeFunction"
    function_name = aws_lambda_function.evidence.function_name
    principal     = "sns.amazonaws.com"
    source_arn    = aws_sns_topic.operations_alerts.arn
}

# SNS -> Lambda
    resource "aws_sns_topic_subscription" "evidence_lambda" {
    topic_arn = aws_sns_topic.operations_alerts.arn
    protocol  = "lambda"
    endpoint  = aws_lambda_function.evidence.arn
}