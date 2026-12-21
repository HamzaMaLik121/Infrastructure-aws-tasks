# =============================================================================
# Task C1 — Secure regional launch baseline
# What this task does:
# Turns on default EBS encryption and forces IMDSv2 (hop limit 1) for EC2. Adds AWS Config recorder
# and rules that flag non-compliant resources.
# Status: not applied yet. C1 also gives the private app instance used for the N5 test.
# Build: ./build.sh makes a PLAN only (no apply). Review it, then apply by hand.
# Evidence: save command output and screenshots in evidence/ after apply.
# =============================================================================

resource "aws_ebs_encryption_by_default" "this" {
  enabled = true
}

resource "aws_ec2_instance_metadata_defaults" "this" {
  http_tokens                 = "required"
  http_put_response_hop_limit = 1
  instance_metadata_tags      = "enabled"
}

data "aws_caller_identity" "current" {}

data "aws_region" "current" {}

resource "aws_s3_bucket" "config" {
  bucket_prefix = "${var.project}-c1-config-"
  force_destroy = true
  tags = {
    Project = var.project
    Owner   = var.owner
    Env     = var.environment
  }
}

resource "aws_s3_bucket_public_access_block" "config" {
  bucket                  = aws_s3_bucket.config.id
  block_public_acls       = true
  block_public_policy     = true
  ignore_public_acls      = true
  restrict_public_buckets = true
}

resource "aws_iam_role" "config" {
  name_prefix = "${var.project}-c1-config-"
  assume_role_policy = jsonencode({
    Version = "2012-10-17"
    Statement = [{
      Effect    = "Allow"
      Principal = { Service = "config.amazonaws.com" }
      Action    = "sts:AssumeRole"
    }]
  })
}

resource "aws_iam_role_policy_attachment" "config" {
  role       = aws_iam_role.config.name
  policy_arn = "arn:aws:iam::aws:policy/service-role/AWS_ConfigRole"
}

resource "aws_s3_bucket_policy" "config" {
  bucket = aws_s3_bucket.config.id
  policy = jsonencode({
    Version = "2012-10-17"
    Statement = [{
      Sid       = "AWSConfigBucketPermissionsCheck"
      Effect    = "Allow"
      Principal = { Service = "config.amazonaws.com" }
      Action    = ["s3:GetBucketAcl", "s3:ListBucket"]
      Resource  = aws_s3_bucket.config.arn
      }, {
      Sid       = "AWSConfigBucketDelivery"
      Effect    = "Allow"
      Principal = { Service = "config.amazonaws.com" }
      Action    = "s3:PutObject"
      Resource  = "${aws_s3_bucket.config.arn}/AWSLogs/${data.aws_caller_identity.current.account_id}/Config/*"
      Condition = { StringEquals = { "s3:x-amz-acl" = "bucket-owner-full-control" } }
    }]
  })
}

resource "aws_config_configuration_recorder" "this" {
  name     = "${var.project}-c1-recorder"
  role_arn = aws_iam_role.config.arn
  recording_group {
    all_supported                 = true
    include_global_resource_types = true
  }
}

resource "aws_config_delivery_channel" "this" {
  name           = "${var.project}-c1-delivery"
  s3_bucket_name = aws_s3_bucket.config.bucket
  depends_on     = [aws_config_configuration_recorder.this, aws_s3_bucket_policy.config]
}

resource "aws_config_configuration_recorder_status" "this" {
  name       = aws_config_configuration_recorder.this.name
  is_enabled = true
  depends_on = [aws_config_delivery_channel.this]
}

resource "aws_config_config_rule" "required_tags" {
  name = "${var.project}-c1-required-tags"
  source {
    owner             = "AWS"
    source_identifier = "REQUIRED_TAGS"
  }
  input_parameters = jsonencode({ tag1Key = "Project", tag2Key = "Owner", tag3Key = "Env" })
  depends_on       = [aws_config_configuration_recorder_status.this]
}

resource "aws_iam_policy" "require_imdsv2" {
  name_prefix = "${var.project}-c1-require-imdsv2-"
  description = "Deny EC2 launches unless IMDSv2 tokens are required."
  policy = jsonencode({
    Version = "2012-10-17"
    Statement = [{
      Sid      = "DenyInsecureMetadataLaunches"
      Effect   = "Deny"
      Action   = ["ec2:RunInstances"]
      Resource = "*"
      Condition = {
        StringNotEquals = {
          "ec2:MetadataHttpTokens" = "required"
        }
      }
    }]
  })
  tags = {
    Project = var.project
    Owner   = var.owner
    Env     = var.environment
  }
}

resource "aws_iam_role_policy_attachment" "require_imdsv2" {
  count      = var.enforcement_role_name == null ? 0 : 1
  role       = var.enforcement_role_name
  policy_arn = aws_iam_policy.require_imdsv2.arn
}
