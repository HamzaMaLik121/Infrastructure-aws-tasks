output "aws_account_id" {
  value = data.aws_caller_identity.current.account_id
}

output "iam_groups" {
  value = {
    cto        = aws_iam_group.cto_admins.name
    developers = aws_iam_group.developers.name
    contractor = aws_iam_group.devops_contractor.name
    finance    = aws_iam_group.finance.name
    auditors   = aws_iam_group.auditors.name
  }
}

output "created_users" {
  value = {
    developers = [for user in aws_iam_user.developers : user.name]
    contractor = aws_iam_user.contractor.name
    finance    = aws_iam_user.finance.name
    auditors   = [for user in aws_iam_user.auditors : user.name]
    cto        = data.aws_iam_user.assignment.user_name
  }
}
