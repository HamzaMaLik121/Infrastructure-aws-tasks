output "root_login_topic_arn" {
  description = "SNS topic ARN used for root console sign-in notifications."
  value       = aws_sns_topic.root_login_alerts.arn
}

output "cloudtrail_name" {
  value = aws_cloudtrail.account_trail.name
}

output "cloudtrail_bucket_name" {
  value = aws_s3_bucket.cloudtrail_logs.bucket
}
