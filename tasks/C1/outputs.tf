output "ebs_encryption_default_enabled" { value = aws_ebs_encryption_by_default.this.enabled }
output "metadata_tokens_required" { value = aws_ec2_instance_metadata_defaults.this.http_tokens }
output "required_tags_config_rule" { value = aws_config_config_rule.required_tags.name }
output "config_bucket" { value = aws_s3_bucket.config.bucket }
output "require_imdsv2_policy_arn" { value = aws_iam_policy.require_imdsv2.arn }
output "imdsv2_policy_attached" { value = var.enforcement_role_name != null }
