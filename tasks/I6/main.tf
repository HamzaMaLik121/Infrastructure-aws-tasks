# =============================================================================
# Task I6 — A delegated admin who cannot escalate
# What this task does:
# Creates a permission boundary and a scoped admin group. The delegated admin can do their job, but
# cannot raise their own rights or leave the boundary.
# Status: run only in the instructor sandbox. Not applied yet.
# Build: ./build.sh makes a PLAN only (no apply). Review it, then apply by hand.
# Evidence: save command output and screenshots in evidence/ after apply.
# =============================================================================

resource "aws_iam_policy" "boundary" {
  name        = "I6-WorkloadRoleBoundary"
  description = "Maximum permissions ceiling for delegated workload roles."
  policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Sid      = "AllowApprovedWorkloadRuntime"
        Effect   = "Allow"
        Action   = ["s3:GetObject", "s3:PutObject"]
        Resource = "${var.workload_bucket_arn}/*"
      },
      {
        Sid      = "AllowWorkloadLogging"
        Effect   = "Allow"
        Action   = ["logs:CreateLogStream", "logs:PutLogEvents"]
        Resource = "arn:aws:logs:*:*:log-group:/aws/workload-*:*"
      },
      {
        Sid      = "AllowWorkloadMetrics"
        Effect   = "Allow"
        Action   = ["cloudwatch:PutMetricData"]
        Resource = "*"
      },
      {
        Sid      = "DenyIAMPrivilegeEscalation"
        Effect   = "Deny"
        Action   = ["iam:*", "organizations:*", "account:*", "billing:*"]
        Resource = "*"
      }
    ]
  })
}
resource "aws_iam_policy" "delegated_admin" {
  name = "I6-Contractor-DelegatedWorkloadRoleAdmin"
  policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Sid      = "CreateWorkloadRolesWithRequiredBoundary"
        Effect   = "Allow"
        Action   = ["iam:CreateRole"]
        Resource = "arn:aws:iam::*:role/workload-${var.contractor_username}-*"
        Condition = {
          ArnEquals = {
            "iam:PermissionsBoundary" = aws_iam_policy.boundary.arn
          }
        }
      },
      {
        Sid      = "ManageOnlyWorkloadRoles"
        Effect   = "Allow"
        Action   = ["iam:PutRolePolicy", "iam:AttachRolePolicy", "iam:UpdateAssumeRolePolicy", "iam:TagRole", "iam:UntagRole", "iam:GetRole", "iam:ListRolePolicies", "iam:ListAttachedRolePolicies"]
        Resource = "arn:aws:iam::*:role/workload-${var.contractor_username}-*"
      },
      {
        Sid      = "DenyBoundaryRemovalOrReplacement"
        Effect   = "Deny"
        Action   = ["iam:DeleteRolePermissionsBoundary", "iam:PutRolePermissionsBoundary"]
        Resource = "arn:aws:iam::*:role/*"
      },
      {
        Sid      = "DeployWorkloads"
        Effect   = "Allow"
        Action   = ["ec2:RunInstances", "ec2:DescribeInstances", "ec2:AssociateIamInstanceProfile", "ec2:ReplaceIamInstanceProfileAssociation", "ecs:RegisterTaskDefinition", "ecs:RunTask", "ecs:DescribeTasks"]
        Resource = "*"
      },
      {
        Sid      = "PassWorkloadRolesToApprovedCompute"
        Effect   = "Allow"
        Action   = "iam:PassRole"
        Resource = "arn:aws:iam::*:role/workload-${var.contractor_username}-*"
        Condition = {
          StringEquals = {
            "iam:PassedToService" = ["ec2.amazonaws.com", "ecs-tasks.amazonaws.com"]
          }
        }
      },
      {
        Sid      = "ManageWorkloadInstanceProfiles"
        Effect   = "Allow"
        Action   = ["iam:CreateInstanceProfile", "iam:AddRoleToInstanceProfile", "iam:RemoveRoleFromInstanceProfile", "iam:GetInstanceProfile"]
        Resource = "arn:aws:iam::*:instance-profile/workload-${var.contractor_username}-*"
      }
    ]
  })
}
resource "aws_iam_group" "delegated" {
  name = "I6-Delegated-Workload-Admins"
}
data "aws_iam_user" "contractor" {
  user_name = var.contractor_username
}
resource "aws_iam_group_membership" "contractor" {
  name  = "I6-Delegated-Workload-Admin-Membership"
  group = aws_iam_group.delegated.name
  users = [data.aws_iam_user.contractor.user_name]
}
resource "aws_iam_group_policy_attachment" "delegated" {
  group      = aws_iam_group.delegated.name
  policy_arn = aws_iam_policy.delegated_admin.arn
}
