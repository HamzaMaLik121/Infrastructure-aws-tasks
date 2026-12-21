output "shared_policy_arn" {
  description = "ARN of the shared squad ABAC policy."
  value       = aws_iam_policy.squad_abac.arn
}

output "attached_group" {
  description = "Existing I2 developer group receiving the shared ABAC policy."
  value       = aws_iam_group_policy_attachment.abac.group
}
