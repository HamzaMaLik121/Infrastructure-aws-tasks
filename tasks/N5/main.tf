# =============================================================================
# Task N5 — Admin access to private servers
# What this task does:
# Creates the SSM instance role and profile for private app instances, and an operator group that can
# start SSM sessions and forward the PostgreSQL port. No bastion, no SSH, no public IP.
# Status: not applied yet. Needs N3 NAT and a private instance (for example from C1) to test.
# Build: ./build.sh makes a PLAN only (no apply). Review it, then apply by hand.
# Evidence: save command output and screenshots in evidence/ after apply.
# =============================================================================

resource "aws_iam_policy" "operator" {
  name        = "N5-SessionManager-Operator"
  description = "Operators can start sessions on tagged private app instances."

  policy = jsonencode({
    Version = "2012-10-17"

    Statement = [
      {
        Sid      = "StartSessionOnAppInstances"
        Effect   = "Allow"
        Action   = "ssm:StartSession"
        Resource = "arn:aws:ec2:*:*:instance/*"

        Condition = {
          StringEquals = {
            "ssm:resourceTag/Project" = var.project
            "ssm:resourceTag/Role"    = var.app_role_tag
          }
        }
      },
      {
        Sid    = "UseApprovedSessionDocuments"
        Effect = "Allow"
        Action = "ssm:StartSession"

        Resource = [
          "arn:aws:ssm:*::document/SSM-SessionManagerRunShell",
          "arn:aws:ssm:*::document/AWS-StartPortForwardingSessionToRemoteHost"
        ]
      },
      {
        Sid      = "ManageOwnSessions"
        Effect   = "Allow"
        Action   = ["ssm:ResumeSession", "ssm:TerminateSession"]
        Resource = "arn:aws:ssm:*:*:session/$${aws:userid}-*"
      },
      {
        Sid    = "DescribeSessionAndInstanceState"
        Effect = "Allow"

        Action = [
          "ssm:DescribeSessions",
          "ssm:GetConnectionStatus",
          "ssm:DescribeInstanceInformation",
          "ec2:DescribeInstances"
        ]

        Resource = "*"
      }
    ]
  })
}

resource "aws_iam_group" "operators" {
  name = "N5-SSM-Operators"
}

resource "aws_iam_group_policy_attachment" "operators" {
  group      = aws_iam_group.operators.name
  policy_arn = aws_iam_policy.operator.arn
}

resource "aws_iam_group_membership" "operators" {
  name  = "N5-SSM-Operator-Membership"
  group = aws_iam_group.operators.name
  users = var.operator_usernames
}

resource "aws_iam_role" "managed_instance" {
  name = "N5-SSM-ManagedInstanceRole"

  assume_role_policy = jsonencode({
    Version = "2012-10-17"
    Statement = [{
      Effect    = "Allow"
      Principal = { Service = "ec2.amazonaws.com" }
      Action    = "sts:AssumeRole"
    }]
  })
}

resource "aws_iam_role_policy_attachment" "ssm_core" {
  role       = aws_iam_role.managed_instance.name
  policy_arn = "arn:aws:iam::aws:policy/AmazonSSMManagedInstanceCore"
}

resource "aws_iam_instance_profile" "managed_instance" {
  name = "N5-SSM-ManagedInstanceProfile"
  role = aws_iam_role.managed_instance.name
}
