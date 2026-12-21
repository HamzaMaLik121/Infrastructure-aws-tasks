resource "aws_iam_group" "cto_admins" { name = "I2-CTO-Admins" }
resource "aws_iam_group" "developers" { name = "I2-Developers" }
resource "aws_iam_group" "devops_contractor" { name = "I2-DevOps-Contractor" }
resource "aws_iam_group" "finance" { name = "I2-Finance" }
resource "aws_iam_group" "auditors" { name = "I2-Auditors" }

resource "aws_iam_group_policy_attachment" "cto_admin" {
  group      = aws_iam_group.cto_admins.name
  policy_arn = "arn:aws:iam::aws:policy/AdministratorAccess"
}


resource "aws_iam_group_policy_attachment" "auditor_security_audit" {
  group      = aws_iam_group.auditors.name
  policy_arn = "arn:aws:iam::aws:policy/SecurityAudit"
}

resource "aws_iam_group_policy_attachment" "finance_billing" {
  group      = aws_iam_group.finance.name
  policy_arn = "arn:aws:iam::aws:policy/job-function/Billing"
}
