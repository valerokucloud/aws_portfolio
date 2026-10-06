# S3 evidence bucket
  resource "aws_s3_bucket" "evidence" {
    bucket = "${var.project_name}-evidence"

    tags = {
      Name        = "${var.project_name}-evidence"
      Description = "Centralized evidence and logs for Project 2"
    }
}

# SSE
  resource "aws_s3_bucket_server_side_encryption_configuration" "evidence" {
    bucket = aws_s3_bucket.evidence.id

    rule {
      apply_server_side_encryption_by_default {
        sse_algorithm = "AES256"
      }
    }
}

# Blocking Public Access
  resource "aws_s3_bucket_public_access_block" "evidence" {
    bucket = aws_s3_bucket.evidence.id

    block_public_acls       = true
    block_public_policy     = true
    ignore_public_acls      = true
    restrict_public_buckets = true
}

# ALB Access Logs - S3 Bucket Policy
  data "aws_caller_identity" "current" {} # Current ID

  resource "aws_s3_bucket_policy" "evidence" {
    bucket = aws_s3_bucket.evidence.id

    policy = jsonencode({
      Version = "2012-10-17"

      Statement = [
        {
          Sid    = "AllowALBLogDelivery"
          Effect = "Allow"

          Principal = {
            Service = "logdelivery.elasticloadbalancing.amazonaws.com"
          }

          Action = "s3:PutObject"

          Resource = "${aws_s3_bucket.evidence.arn}/alb/access-logs/AWSLogs/${data.aws_caller_identity.current.account_id}/*"

          Condition = {
            StringEquals = {
              "s3:x-amz-acl" = "bucket-owner-full-control"
            }
          }
        },
        {
          Sid    = "AllowALBLogDeliveryCheck"
          Effect = "Allow"

          Principal = {
            Service = "logdelivery.elasticloadbalancing.amazonaws.com"
          }

          Action = "s3:GetBucketAcl"

          Resource = aws_s3_bucket.evidence.arn
        },
        {
          Sid    = "AllowFISLogDelivery"
          Effect = "Allow"

          Principal = {
            Service = "delivery.logs.amazonaws.com"
          }

          Action = "s3:PutObject"

          Resource = "${aws_s3_bucket.evidence.arn}/fis-experiments/*"

          Condition = {
            StringEquals = {
              "s3:x-amz-acl"      = "bucket-owner-full-control"
              "aws:SourceAccount" = data.aws_caller_identity.current.account_id
            }
          }
        },
        {
          Sid    = "AllowFISLogDeliveryAclCheck"
          Effect = "Allow"

          Principal = {
            Service = "delivery.logs.amazonaws.com"
          }

          Action = "s3:GetBucketAcl"

          Resource = aws_s3_bucket.evidence.arn
        }
      ]
    })
}
