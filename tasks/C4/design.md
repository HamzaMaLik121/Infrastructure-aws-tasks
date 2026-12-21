# C4 — Scheduled and cross-region EBS recovery

## Decision record

AWS Backup plan creates daily recovery points retained 7 days and weekly recovery points retained 28 days, copying each point from ap-south-1 to ap-southeast-1. Resources are selected by Project tag. Alternative: EBS DLM is simpler for EBS-only schedules but has less unified cross-service restore governance; AWS Backup is selected for cross-region recovery. Cost is backup storage, cross-region copy storage, and transfer; calculate using protected GB and changed-block rate. Acceptance still requires writing a marker file, restoring in a different AZ and Singapore, deleting/recovering a recovery point, and timing restore against the 4-hour RTO.

## Options and trade-offs

| Option | Money | Resilience / recovery | Operations |
|---|---|---|---|
| AWS Backup daily + weekly lifecycle + cross-region copy | Backup GB-month, copy storage and inter-region transfer | Central vaults, scheduled recovery points and DR copy | One plan for tagged resources; restore drills still required |
| EBS Data Lifecycle Manager | Often simpler for EBS-only snapshots | Good snapshot automation but less unified cross-service governance | Fewer moving parts, but separate policy if RDS/S3 protection is added |

**Chosen:** AWS Backup because the capstone also protects PostgreSQL and requires cross-region recovery evidence.

## Deployment assumptions

- Region: `ap-south-1` (PDF region); DR copy in `ap-southeast-1`.
- Tags: `Project=bootcamp`, `Owner=Hamza`, `Env=lab`.
- Terraform scripts create a plan only. Review cost and blast radius before manual apply.
- Never mark acceptance evidence passed until the AWS command output and timestamp are captured.

## Verification

See `evidence/acceptance-checklist.md` and task scripts. Local validation is not proof of deployed behavior.
