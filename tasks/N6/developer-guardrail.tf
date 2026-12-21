resource "aws_iam_policy" "deny_bpa_changes" {
  name        = "N6-Deny-Developer-VPC-BPA-Changes"
  description = "Developers cannot change the account/region VPC Block Public Access control."
  policy = jsonencode({
    Version = "2012-10-17"
    Statement = [{
      Effect = "Deny"
      Action = [
        "ec2:ModifyVpcBlockPublicAccessOptions",
        "ec2:CreateVpcBlockPublicAccessExclusion",
        "ec2:ModifyVpcBlockPublicAccessExclusion",
        "ec2:DeleteVpcBlockPublicAccessExclusion"
      ]
      Resource = "*"
    }]
  })
}
resource "aws_iam_group_policy_attachment" "developer_guardrail" {
  group      = "I2-Developers"
  policy_arn = aws_iam_policy.deny_bpa_changes.arn
}
