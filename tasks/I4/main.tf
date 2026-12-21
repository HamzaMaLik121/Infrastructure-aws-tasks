# =============================================================================
# Task I4 — Access for the monitoring vendor
# What this task does:
# Creates a role in our account that an external vendor account can assume with an external ID. The
# role can read EC2 and CloudWatch, and cannot touch S3. Session lasts 1 hour.
# Status: needs the partner account ID. Not applied yet.
# Build: ./build.sh makes a PLAN only (no apply). Review it, then apply by hand.
# Evidence: save command output and screenshots in evidence/ after apply.
# =============================================================================

resource "aws_iam_role" "vendor" {
  name                 = "I4-MonitoringVendorReadOnly"
  description          = "Cross-account monitoring inventory and metrics only."
  max_session_duration = 3600
  assume_role_policy = jsonencode({
    Version = "2012-10-17"
    Statement = [{
      Effect    = "Allow"
      Principal = { AWS = "arn:aws:iam::${var.vendor_account_id}:root" }
      Action    = "sts:AssumeRole"
      Condition = { StringEquals = { "sts:ExternalId" = var.external_id } }
    }]
  })
  tags = merge(local.common_tags, { Task = "I4" })
}
resource "aws_iam_role_policy" "vendor_read" {
  name = "I4-MonitoringInventoryAndMetricsOnly"
  role = aws_iam_role.vendor.id
  policy = jsonencode({
    Version = "2012-10-17"
    Statement = [{
      Effect = "Allow"
      Action = [
        "ec2:DescribeInstances", "ec2:DescribeTags", "ec2:DescribeRegions",
        "ec2:DescribeAvailabilityZones", "cloudwatch:GetMetricData",
        "cloudwatch:GetMetricStatistics", "cloudwatch:ListMetrics", "tag:GetResources"
      ]
      Resource = "*"
    }]
  })
}
