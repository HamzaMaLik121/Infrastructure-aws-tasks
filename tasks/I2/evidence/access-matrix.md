# I2 Access Matrix — Expected Results

This is the expected policy matrix. Replace/append actual results after testing; do not treat expected results as test evidence.

| Test | CTO | Developer | Contractor | Finance | Auditor |
|---|---|---|---|---|---|
| Describe EC2 instances | Allow | Allow | Allow (read-only baseline) | Deny | Allow |
| Read VPC configuration | Allow | Allow | Allow | Deny | Allow |
| List S3 buckets | Allow | Allow | Allow | Deny | Allow |
| Download S3 object | Allow | Deny by default | Deny by default | Deny | Deny |
| Stop dev instance | Allow | Allow when Env=dev | Deny until contractor write scope is approved | Deny | Deny |
| Stop staging instance | Allow | Allow when Env=staging | Deny until contractor write scope is approved | Deny | Deny |
| Stop prod instance | Allow | Deny | Deny | Deny | Deny |
| Read prod configuration | Allow | Allow | Allow | Deny | Allow |
| List IAM users | Allow | Deny | Deny | Deny | Allow via SecurityAudit where supported |
| Create IAM policies | Allow | Deny | Deny | Deny | Deny |
| View bills | Allow | Deny | Deny | Allow | Deny |
| View budgets | Allow | Deny | Deny | Allow | Deny |

**Important:** this package is an initial implementation scaffold, not proof that every cell passes. The contractor's write scope and full auditor data-plane exclusions must be finalized and tested against the services actually used. AWS IAM policies are additive; review all pre-existing user/group/role permissions before declaring least privilege.
