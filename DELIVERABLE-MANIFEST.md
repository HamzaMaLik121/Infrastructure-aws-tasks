# AntonX AWS Architecture Tasks — source package manifest

## Included

- Preserved the existing I1-I8 and N1-N9 task material and recorded prior AWS-account status without claiming new deployment.
- Implemented C1-C4 task Terraform: regional EC2/EBS defaults and AWS Config tag detection; versioned S3/SSM release pointer and deployment document; encrypted gp3 benchmark volumes with optional SSM/fio host; AWS Backup daily/weekly retention and cross-region copy.
- Implemented reusable `modules/rahbar-platform` and C5-C9/X1 roots for VPC, ALB, stable/canary ASGs, SSM, S3 logs/photos, RDS PostgreSQL, Secrets Manager, connection draining, scaling, Global Accelerator and alarm-triggered canary rollback.
- Added Rahbar demo API, Dockerfile/Compose, endpoint tests, k6 smoke/canary/drain tests, restartable nightly job, and rollback Lambda ZIP.
- Added task-specific design records, diagrams, acceptance checklists, operational scripts, X1 traceability matrix, cost estimate and review outline.
- Updated assignment status, execution order, cost notes, evidence standard and validation script.

## Explicitly pending

- Terraform CLI `fmt`, `init`, `validate`, and plans were not run in the packaging environment because Terraform is not installed there. Run `scripts/validate-terraform.sh` on the Mac before applying.
- AWS-side acceptance evidence is pending: IAM/Config tests, release rollout, fio benchmark, backup restores, load/scaling/drain tests, canary rollback, TLS/canary/Global Accelerator checks, AZ game day, X1 clean build and teardown.
- C8/X1 need a validated ACM certificate ARN for HTTPS acceptance. X1 also needs `TF_VAR_db_password` supplied securely in the shell.
- Docker image build and k6 execution were not run here.

## Safety

- No Terraform state, `.terraform`, provider cache, Git history, real `terraform.tfvars`, plans, `.env`, PEM/private keys or AWS credentials are included.
- The Lambda ZIP under `capstone/rollback/rollback.zip` is an intentional deployment artifact and is included.
- All C-task/X1 build scripts create plans only. No apply or destroy ran during this work.
- Preserve existing I1/I2/I3 AWS resources and local state. Extract this ZIP over the existing project folder; do not delete the existing folder or its state files.

## Local validation performed

- All shell scripts passed `bash -n`.
- Rahbar API local tests passed: health, v1/v2 exact compatibility, release, DB-not-configured, photo-storage-not-configured and slow request.
- Bad-canary simulation passed: health remains 200, v2 route returns 500, legacy route remains 200.
- Restartable reconciliation job test passed.
- Terraform validation was not run; do not treat local application tests as Terraform or AWS acceptance evidence.
