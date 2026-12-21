# =============================================================================
# Task C4 — Scheduled and cross-region EBS recovery
# What this task does:
# Builds AWS Backup vaults in ap-south-1 and ap-southeast-1. A daily plan keeps 7 daily recovery
# points and copies a weekly one to the DR vault with 28-day retention. Only resources tagged
# BackupPlan=C4 are selected.
# Status: not applied yet.
# Build: ./build.sh makes a PLAN only (no apply). Review it, then apply by hand.
# Evidence: save command output and screenshots in evidence/ after apply.
# =============================================================================

resource "aws_backup_vault" "primary" {
  name = "${var.project}-c4-primary"
}
resource "aws_backup_vault" "dr" {
  provider = aws.dr
  name     = "${var.project}-c4-dr"
}
resource "aws_iam_role" "backup" {
  name = "${var.project}-c4-backup-role"
  assume_role_policy = jsonencode({
    Version   = "2012-10-17"
    Statement = [{ Effect = "Allow", Principal = { Service = "backup.amazonaws.com" }, Action = "sts:AssumeRole" }]
  })
}
resource "aws_iam_role_policy_attachment" "backup" {
  role       = aws_iam_role.backup.name
  policy_arn = "arn:aws:iam::aws:policy/service-role/AWSBackupServiceRolePolicyForBackup"
}
resource "aws_iam_role_policy_attachment" "restore" {
  role       = aws_iam_role.backup.name
  policy_arn = "arn:aws:iam::aws:policy/service-role/AWSBackupServiceRolePolicyForRestores"
}
resource "aws_backup_plan" "this" {
  name = "${var.project}-c4-daily-weekly"
  rule {
    rule_name         = "daily-seven-days"
    target_vault_name = aws_backup_vault.primary.name
    schedule          = "cron(0 2 * * ? *)"
    lifecycle { delete_after = 7 }
    copy_action {
      destination_vault_arn = aws_backup_vault.dr.arn
      lifecycle { delete_after = 7 }
    }
  }
  rule {
    rule_name         = "weekly-four-weeks"
    target_vault_name = aws_backup_vault.primary.name
    schedule          = "cron(0 3 ? * SUN *)"
    lifecycle { delete_after = 28 }
    copy_action {
      destination_vault_arn = aws_backup_vault.dr.arn
      lifecycle { delete_after = 28 }
    }
  }
}
resource "aws_backup_selection" "tagged" {
  name         = "${var.project}-c4-project-volumes"
  iam_role_arn = aws_iam_role.backup.arn
  plan_id      = aws_backup_plan.this.id
  selection_tag {
    type  = "STRINGEQUALS"
    key   = "BackupPlan"
    value = "C4"
  }
}
