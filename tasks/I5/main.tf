# =============================================================================
# Task I5 — Team self-service without a policy per person
# What this task does:
# One shared ABAC policy lets developers manage EC2 only when the instance tag Squad matches their own
# Squad tag. We attach it to the existing I2 developer identities.
# Status: not applied yet.
# Build: ./build.sh makes a PLAN only (no apply). Review it, then apply by hand.
# Evidence: save command output and screenshots in evidence/ after apply.
# =============================================================================

resource "aws_iam_policy" "squad_abac" {
  name        = "I5-Squad-ABAC-EC2-Management"
  description = "Shared ABAC policy: developers manage EC2 only when resource Squad matches their principal Squad tag."
  policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Sid      = "AllowInventory"
        Effect   = "Allow"
        Action   = ["ec2:DescribeInstances", "ec2:DescribeTags"]
        Resource = "*"
      },
      {
        Sid      = "AllowOwnSquadInstances"
        Effect   = "Allow"
        Action   = ["ec2:StartInstances", "ec2:StopInstances", "ec2:RebootInstances", "ec2:TerminateInstances"]
        Resource = "*"
        Condition = {
          StringEquals = {
            "aws:ResourceTag/Squad" = "$${aws:PrincipalTag/Squad}"
          }
        }
      },
      {
        Sid      = "AllowLaunchWithOwnSquadTag"
        Effect   = "Allow"
        Action   = ["ec2:RunInstances"]
        Resource = "*"
        Condition = {
          StringEquals = {
            "aws:RequestTag/Squad" = "$${aws:PrincipalTag/Squad}"
          }
        }
      },
      {
        Sid      = "AllowCreateTagsOnlyDuringLaunch"
        Effect   = "Allow"
        Action   = ["ec2:CreateTags"]
        Resource = "*"
        Condition = {
          StringEquals = {
            "ec2:CreateAction"     = "RunInstances"
            "aws:RequestTag/Squad" = "$${aws:PrincipalTag/Squad}"
          }
        }
      },
      {
        Sid      = "DenyChangingSquadTagAfterLaunch"
        Effect   = "Deny"
        Action   = ["ec2:CreateTags"]
        Resource = "*"
        Condition = {
          "ForAnyValue:StringEquals" = {
            "aws:TagKeys" = ["Squad"]
          }
          "StringNotEqualsIfExists" = {
            "ec2:CreateAction" = "RunInstances"
          }
        }
      },
      {
        Sid      = "DenyDeletingSquadTag"
        Effect   = "Deny"
        Action   = ["ec2:DeleteTags"]
        Resource = "*"
        Condition = {
          "ForAnyValue:StringEquals" = {
            "aws:TagKeys" = ["Squad"]
          }
        }
      }
    ]
  })
  tags = merge(local.common_tags, { Task = "I5" })
}
resource "aws_iam_group_policy_attachment" "abac" {
  group      = "I2-Developers"
  policy_arn = aws_iam_policy.squad_abac.arn
}
