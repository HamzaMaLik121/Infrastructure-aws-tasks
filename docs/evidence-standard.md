# Evidence standard (from assignment rules)

For every acceptance criterion, capture:
1. The exact command or automated check.
2. Trimmed output saved under `tasks/TASK_ID/evidence/`.
3. One sentence saying exactly what the output proves.
4. A screenshot only as supporting visual evidence, with the terminal command/output visible where possible.

Never claim a criterion passed from a design diagram, a Terraform plan, or an unverified AWS resource list. A plan proves proposed changes, not that the deployed system works. Keep sensitive credentials, state files, tfvars and tokens out of Git.
