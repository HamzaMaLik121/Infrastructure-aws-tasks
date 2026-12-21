data "aws_iam_policy_document" "require_mfa" {
  statement {
    sid    = "DenyActionsWithoutMFA"
    effect = "Deny"
    not_actions = [
      "sts:GetSessionToken",
      "iam:CreateVirtualMFADevice",
      "iam:EnableMFADevice",
      "iam:ListVirtualMFADevices",
      "iam:ListMFADevices",
      "iam:ResyncMFADevice",
      "iam:ListUsers",
      "iam:GetUser"
    ]
    resources = ["*"]
    condition {
      test     = "BoolIfExists"
      variable = "aws:MultiFactorAuthPresent"
      values   = ["false"]
    }
  }
}

resource "aws_iam_policy" "require_mfa" {
  name        = "I2-Require-MFA-For-API-Access"
  description = "Deny ordinary API actions unless the request uses an MFA-authenticated session."
  policy      = data.aws_iam_policy_document.require_mfa.json
}

resource "aws_iam_group_policy_attachment" "mfa_cto" {
  group      = aws_iam_group.cto_admins.name
  policy_arn = aws_iam_policy.require_mfa.arn
}
resource "aws_iam_group_policy_attachment" "mfa_developers" {
  group      = aws_iam_group.developers.name
  policy_arn = aws_iam_policy.require_mfa.arn
}
resource "aws_iam_group_policy_attachment" "mfa_contractor" {
  group      = aws_iam_group.devops_contractor.name
  policy_arn = aws_iam_policy.require_mfa.arn
}
resource "aws_iam_group_policy_attachment" "mfa_finance" {
  group      = aws_iam_group.finance.name
  policy_arn = aws_iam_policy.require_mfa.arn
}
resource "aws_iam_group_policy_attachment" "mfa_auditors" {
  group      = aws_iam_group.auditors.name
  policy_arn = aws_iam_policy.require_mfa.arn
}

data "aws_iam_policy_document" "developer_environment_access" {
  statement {
    sid       = "AllowChangesToDevAndStagingTaggedResources"
    effect    = "Allow"
    actions   = ["ec2:StartInstances", "ec2:StopInstances", "ec2:RebootInstances", "ec2:TerminateInstances", "ec2:ModifyInstanceAttribute", "ec2:CreateTags", "ec2:DeleteTags"]
    resources = ["*"]
    condition {
      test     = "StringEquals"
      variable = "ec2:ResourceTag/Env"
      values   = ["dev", "staging"]
    }
  }

  statement {
    sid       = "AllowReadOnlyProductionAndInventory"
    effect    = "Allow"
    actions   = ["ec2:Describe*", "elasticloadbalancing:Describe*", "autoscaling:Describe*", "rds:Describe*", "s3:ListAllMyBuckets", "s3:GetBucketLocation", "s3:GetBucketTagging", "s3:GetBucketPolicyStatus"]
    resources = ["*"]
  }

  statement {
    sid       = "DenyChangesToProductionTaggedResources"
    effect    = "Deny"
    actions   = ["ec2:StartInstances", "ec2:StopInstances", "ec2:RebootInstances", "ec2:TerminateInstances", "ec2:ModifyInstanceAttribute", "ec2:CreateTags", "ec2:DeleteTags"]
    resources = ["*"]
    condition {
      test     = "StringEquals"
      variable = "ec2:ResourceTag/Env"
      values   = ["prod"]
    }
  }
}

resource "aws_iam_policy" "developer_inventory_read" {
  name        = "I2-Developer-Configuration-Read"
  description = "Read infrastructure inventory and bucket configuration without object access."
  policy = jsonencode({
    Version = "2012-10-17"
    Statement = [{
      Effect   = "Allow"
      Action   = ["ec2:Describe*", "elasticloadbalancing:Describe*", "autoscaling:Describe*", "rds:Describe*", "s3:ListAllMyBuckets", "s3:GetBucketLocation", "s3:GetBucketTagging", "s3:GetBucketPolicyStatus"]
      Resource = "*"
    }]
  })
}

resource "aws_iam_group_policy_attachment" "developer_inventory_read" {
  group      = aws_iam_group.developers.name
  policy_arn = aws_iam_policy.developer_inventory_read.arn
}

resource "aws_iam_policy" "contractor_inventory_read" {
  name        = "I2-Contractor-Configuration-Read"
  description = "Read infrastructure inventory while write scope is being approved."
  policy = jsonencode({
    Version = "2012-10-17"
    Statement = [{
      Effect   = "Allow"
      Action   = ["ec2:Describe*", "elasticloadbalancing:Describe*", "autoscaling:Describe*", "rds:Describe*", "iam:Get*", "iam:List*", "s3:ListAllMyBuckets", "s3:GetBucketLocation", "s3:GetBucketTagging", "s3:GetBucketPolicyStatus"]
      Resource = "*"
    }]
  })
}

resource "aws_iam_group_policy_attachment" "contractor_inventory_read" {
  group      = aws_iam_group.devops_contractor.name
  policy_arn = aws_iam_policy.contractor_inventory_read.arn
}

resource "aws_iam_policy" "developer_environment_access" {
  name        = "I2-Developer-Dev-Staging-Only"
  description = "Allows selected EC2 changes in dev/staging and read-only inventory including production."
  policy      = data.aws_iam_policy_document.developer_environment_access.json
}

resource "aws_iam_group_policy_attachment" "developer_environment_access" {
  group      = aws_iam_group.developers.name
  policy_arn = aws_iam_policy.developer_environment_access.arn
}

data "aws_iam_policy_document" "auditor_data_denied" {
  statement {
    sid    = "DenyCustomerDataReads"
    effect = "Deny"
    actions = [
      "s3:GetObject", "s3:GetObjectVersion", "s3:SelectObjectContent",
      "dynamodb:GetItem", "dynamodb:BatchGetItem", "dynamodb:Query", "dynamodb:Scan",
      "secretsmanager:GetSecretValue", "ssm:GetParameter", "ssm:GetParameters", "ssm:GetParametersByPath",
      "rds-data:ExecuteStatement", "rds-data:BatchExecuteStatement",
      "logs:GetLogEvents", "logs:FilterLogEvents"
    ]
    resources = ["*"]
  }
}

resource "aws_iam_policy" "auditor_data_denied" {
  name        = "I2-Auditor-No-Customer-Data"
  description = "Explicitly denies common customer-data retrieval APIs to auditors."
  policy      = data.aws_iam_policy_document.auditor_data_denied.json
}

resource "aws_iam_group_policy_attachment" "auditor_data_denied" {
  group      = aws_iam_group.auditors.name
  policy_arn = aws_iam_policy.auditor_data_denied.arn
}

resource "aws_iam_policy" "finance_budgets" {
  name        = "I2-Finance-Budgets-Only"
  description = "Allows viewing and managing AWS Budgets and viewing billing information."
  policy = jsonencode({
    Version = "2012-10-17"
    Statement = [{
      Effect = "Allow"
      Action = [
        "aws-portal:ViewBilling", "aws-portal:ViewUsage", "billing:Get*", "billing:List*",
        "budgets:ViewBudget", "budgets:Describe*", "budgets:List*", "ce:Get*", "ce:Describe*", "ce:List*",
        "cur:DescribeReportDefinitions", "payments:List*", "payments:Get*", "invoicing:Get*", "invoicing:List*"
      ]
      Resource = "*"
    }]
  })
}

resource "aws_iam_group_policy_attachment" "finance_budgets" {
  group      = aws_iam_group.finance.name
  policy_arn = aws_iam_policy.finance_budgets.arn
}
