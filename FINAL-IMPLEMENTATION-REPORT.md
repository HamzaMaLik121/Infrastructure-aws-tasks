# Final implementation report — compute and capstone pass

## Changes made to this source package

- Replaced C1-C4 scaffold Terraform with regional EC2/EBS defaults + AWS Config tagging detection, versioned S3/SSM release pointer, EBS performance test volumes/optional fio host, and AWS Backup daily/weekly cross-region plan.
- Added reusable `modules/rahbar-platform` for C5-C9/X1: three-AZ VPC, public ALB, stable/canary ASGs, IMDSv2, encrypted gp3 root disks, SSM instance role, private S3 log bucket, isolated PostgreSQL subnets/RDS, Secrets Manager credentials, ALB draining, target tracking, and optional Global Accelerator static IPs.
- Added CloudWatch/EventBridge/Lambda canary auto-rollback path, enabled in C7 and X1. C7 deliberately enables a bad canary response for the rollback exercise.
- Added Rahbar demo API, Dockerfile/Compose file, local endpoint tests, k6 load/canary/drain scripts, restartable checkpointed reconciliation job, and rollback Lambda package.
- Added task design records, diagrams, evidence procedures/checklists, X1 architecture, requirements traceability, cost model and 20-minute review outline.
- Updated build scripts to create plans only; no automatic apply. Teardown scripts require task-local state and an explicit confirmation phrase.
- Preserved existing I/N task contents and prior AWS-account status notes. No AWS resources were created, modified or destroyed by this packaging work.

## Checks actually run

- `bash -n` across all `.sh` files: PASS.
- `scripts/capstone-local-check.sh`: PASS (5 API tests including exact v1/v2 response compatibility, health, release, DB-not-configured response, slow request; bad-canary simulation; checkpoint job).
- `capstone/jobs/test-restart.sh`: PASS (job resumes from checkpoint and completes).
- Archive integrity: checked before delivery.

## Not run / deployment inputs

- Terraform CLI was not installed in the packaging environment; `terraform fmt`, `init`, `validate`, and `plan` have NOT been run. Run `scripts/validate-terraform.sh` on the Mac before any apply.
- Docker build and k6 load tests were not run in this environment.
- AWS-dependent checks (Config compliance, SSM deployment, fio measurements, backup restores, ASG scaling/draining, Lambda rollback, TLS 1.1 refusal, Global Accelerator addresses, AZ game day, clean-region teardown) remain pending actual deployment and evidence.
- X1 requires a secure `TF_VAR_db_password` environment variable. C8/X1 require a validated ACM certificate ARN for HTTPS acceptance.
- The capstone's app EC2 instances use public subnets for this disposable lab's outbound package installation, but accept application traffic only from the ALB. PostgreSQL is in isolated subnets and is not publicly accessible. Production hardening should move app nodes into private subnets with NAT/VPC endpoints.

## Important

This package is implementation-complete at source level for C1-C9/X1, but it is not an AWS-verified submission until Terraform validation, plan review, controlled apply, acceptance evidence and teardown are completed. Do not label pending acceptance items as passed.
