resource "aws_iam_user" "developers" {
  for_each = local.developer_users
  name     = each.value
  tags     = local.common_tags
}

resource "aws_iam_user" "contractor" {
  name = var.contractor_username
  tags = local.common_tags
}

resource "aws_iam_user" "finance" {
  name = var.finance_username
  tags = local.common_tags
}

resource "aws_iam_user" "auditors" {
  for_each = local.auditor_users
  name     = each.value
  tags     = local.common_tags
}

resource "aws_iam_group_membership" "cto" {
  name  = "i2-cto-membership"
  users = [data.aws_iam_user.assignment.user_name]
  group = aws_iam_group.cto_admins.name
}

resource "aws_iam_group_membership" "developers" {
  name  = "i2-developer-membership"
  users = [for user in aws_iam_user.developers : user.name]
  group = aws_iam_group.developers.name
}

resource "aws_iam_group_membership" "contractor" {
  name  = "i2-contractor-membership"
  users = var.contractor_active ? [aws_iam_user.contractor.name] : []
  group = aws_iam_group.devops_contractor.name
}

resource "aws_iam_group_membership" "finance" {
  name  = "i2-finance-membership"
  users = [aws_iam_user.finance.name]
  group = aws_iam_group.finance.name
}

resource "aws_iam_group_membership" "auditors" {
  name  = "i2-auditor-membership"
  users = [for user in aws_iam_user.auditors : user.name]
  group = aws_iam_group.auditors.name
}
