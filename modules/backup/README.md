# AWS Backup module

Creates a backup vault, service role, daily backup plan, tag-based resource selection and optional cross-region copy action.

Required input: `name`. Defaults: daily at 02:00 UTC, 28-day lifecycle, select resources tagged `Project=bootcamp`. Optional `copy_destination_vault_arn` enables a copy action.

Outputs: vault ARN, plan ID and selection ID.

The destination vault must already exist and its KMS/backup policies must permit copy. This module does not create a cross-region destination vault, vault lock, restore testing or backup notifications; add those explicitly in the task that requires them.
