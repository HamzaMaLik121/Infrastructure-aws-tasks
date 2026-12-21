# C1 evidence

Regional EC2 metadata defaults require IMDSv2 and EBS encryption is enabled by default. AWS Config `REQUIRED_TAGS` detects missing `Project`, `Owner` or `Env` tags.

For server-side rejection of an explicit insecure launch, set `enforcement_role_name` to the existing IAM role used by the test launch principal. Terraform attaches `require_imdsv2_policy_arn`, which denies `ec2:RunInstances` unless `ec2:MetadataHttpTokens=required`. If no role is supplied, the regional default is secure but an explicit override is not denied; do not mark acceptance criterion 1 as passed.

C1 changes regional account defaults. Review the plan carefully. Destroying the C1 state may revert the EBS encryption default and EC2 metadata defaults; do not run teardown until you have decided whether those secure defaults should remain enabled.
