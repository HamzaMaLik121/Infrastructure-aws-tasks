output "mfa_enforcement_policy_arn" {
  description = "Group policy requiring MFA-authenticated sessions for normal API actions."
  value       = aws_iam_policy.require_mfa.arn
}

# IAM users must enroll their own virtual or hardware MFA device.
# This configuration does not create or store MFA seed material.
