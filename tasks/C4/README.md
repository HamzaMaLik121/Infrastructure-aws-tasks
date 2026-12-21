# C4 — Scheduled and cross-region EBS recovery

Implementation is in `main.tf`; outputs are in `outputs.tf`. `build.sh` runs format check, init, validate and plan only. It does not apply. Review `terraform show tfplan` and estimated cost before manual apply. `teardown.sh` requires the task-local state file and an exact confirmation string.

See `design.md`, `diagram.mmd`, and `evidence/acceptance-checklist.md`. The acceptance checks that require AWS deployment remain pending until evidence is captured.


## Protect only explicitly selected test volumes

The backup selection deliberately uses `BackupPlan=C4`, not the broad `Project=bootcamp` tag, so it cannot silently enroll every bootcamp resource in the account. Tag only intended resources with `BackupPlan=C4` before the backup window. The X1 RDS instance is tagged for this plan; C3 test volumes are not automatically selected unless explicitly tagged. Cross-region copy is to `ap-southeast-1`.
