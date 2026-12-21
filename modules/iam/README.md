# IAM account password-policy module

Applies one account-global IAM password policy. Defaults preserve the earlier I1 baseline: minimum length 14, uppercase/lowercase/numbers/symbols required, users can change passwords, no forced expiry, and no password reuse-history setting.

All values are configurable through `variables.tf`. Outputs expose the configured minimum password length.

This module manages only the account password policy. It does not create IAM users/groups, MFA devices, roles, permission boundaries or access keys; those belong in task-specific roots. Apply it only from one authoritative Terraform state because the password policy is account-global.
