# =============================================================================
# Task I2 — An access model for the people
# What this task does:
# Creates the IAM groups, users and managed policies for the squads and developers. Each person gets
# access through a group, not through one-off user policies.
# Status: already applied. Keep the live users and state. Do not reapply blindly.
# Build: ./build.sh makes a PLAN only (no apply). Review it, then apply by hand.
# Evidence: save command output and screenshots in evidence/ after apply.
# =============================================================================

data "aws_caller_identity" "current" {}

data "aws_iam_user" "assignment" {
  user_name = var.assignment_username
}

locals {
  common_tags = {
    Project = "bootcamp"
    Owner   = var.owner_tag
    Env     = "lab"
    Task    = "I2"
  }

  developer_users = toset(var.developer_usernames)
  auditor_users   = toset(var.auditor_usernames)
}
