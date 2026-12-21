output "vpc_id" { value = aws_vpc.this.id }
output "alb_dns_name" { value = aws_lb.this.dns_name }
output "alb_arn" { value = aws_lb.this.arn }
output "stable_asg_name" { value = aws_autoscaling_group.stable.name }
output "canary_asg_name" { value = aws_autoscaling_group.canary.name }
output "log_bucket" { value = aws_s3_bucket.logs.bucket }
output "database_endpoint" { value = try(aws_db_instance.this[0].address, null) }
output "https_enabled" { value = var.certificate_arn != null }
output "canary_weight" { value = var.canary_weight }

output "global_accelerator_ips" {
  value = try(aws_globalaccelerator_accelerator.this[0].ip_sets[0].ip_addresses, [])
}
output "auto_rollback_alarm_name" {
  value = try(aws_cloudwatch_metric_alarm.canary_5xx[0].alarm_name, null)
}

output "photo_bucket" {
  value = try(aws_s3_bucket.photos[0].bucket, null)
}
