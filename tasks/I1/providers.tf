# I1 is already applied in us-east-1. Do not change this region without a reviewed migration plan;
# changing it would replace the live CloudTrail trail, S3 bucket, SNS topic and EventBridge rule.
provider "aws" {
  region = "us-east-1"
}
