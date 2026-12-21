resource "aws_backup_vault" "this" {
  name = var.name
  tags = var.tags
}
resource "aws_iam_role" "backup" {
  name = "${var.name}-backup-service-role"
  assume_role_policy = jsonencode({
    Version = "2012-10-17"
    Statement = [{
      Effect    = "Allow"
      Principal = { Service = "backup.amazonaws.com" }
      Action    = "sts:AssumeRole"
    }]
  })
  tags = var.tags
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
  name = var.name
  rule {
    rule_name         = "daily-${var.name}"
    target_vault_name = aws_backup_vault.this.name
    schedule          = var.schedule_expression
    start_window      = 60
    completion_window = 180
    lifecycle {
      delete_after = var.delete_after_days
    }
    dynamic "copy_action" {
      for_each = var.copy_destination_vault_arn == null ? [] : [var.copy_destination_vault_arn]
      content {
        destination_vault_arn = copy_action.value
        lifecycle {
          delete_after = var.delete_after_days
        }
      }
    }
  }
  tags = var.tags
}
resource "aws_backup_selection" "tagged" {
  name         = "${var.name}-tagged-resources"
  iam_role_arn = aws_iam_role.backup.arn
  plan_id      = aws_backup_plan.this.id
  selection_tag {
    type  = "STRINGEQUALS"
    key   = var.selection_tag_key
    value = var.selection_tag_value
  }
}
