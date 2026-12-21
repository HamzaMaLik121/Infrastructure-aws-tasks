# AntonX — AWS Architecture Tasks

Repository for Haroon Khan / AntonX's 27-task AWS Architecture assignment.

## Assignment structure

- `tasks/I1-I8`: IAM and access design.
- `tasks/N1-N9`: VPC and networking.
- `tasks/C1-C9`: EC2, EBS, Auto Scaling, release and load balancing.
- `tasks/X1`: integrated Rahbar capstone.
- `modules/`: reusable Terraform building blocks, including `rahbar-platform`.
- `capstone/rahbar-api`: runnable demo API used by C5-C9/X1.
- `capstone/jobs`: restartable nightly reconciliation job.
- `capstone/rollback`: EventBridge-triggered canary rollback Lambda package.
- `docs/`: assignment index, design questions, region decisions, execution order and evidence rules.

## Lab choices

- Region: `ap-south-1` (PDF default). Existing I1 resources stay in `us-east-1` because I1 is already applied and a region change would replace them.
- C4 disaster-recovery copy destination: `ap-southeast-1`.
- Tags: `Project=bootcamp`, `Owner=Hamza`, `Env=lab`.

## Local capstone test

From repository root:

```bash
./scripts/capstone-local-check.sh
./capstone/jobs/test-restart.sh
```

The demo API supports `/health`, `/api/v2/status`, `/api/v1/status`, `/release`, `/db/health`, and `/slow?seconds=20`. The v1 route is an exact response-compatible alias in a healthy release. `APP_BAD_RELEASE=true` simulates a broken canary API response while keeping its health endpoint healthy so the C7 alarm/rollback path can be exercised.

## Terraform workflow and safety

Each task has independent state. Every C-task/X1 `build.sh` formats, initializes, validates and creates a plan only; it never applies. Review `terraform show tfplan` and cost before manually applying. Teardown is limited to that task's state and requires a task-specific confirmation phrase.

Run `scripts/validate-terraform.sh` to format/init/validate all configured task roots and modules. See `docs/WORK-LOG.md` for the checks run in this alignment pass. Do not apply until validation and a plan review succeed.

X1 requires `TF_VAR_db_password` set in the shell. C8/X1 HTTPS tests require a validated ACM certificate ARN in `ap-south-1`; without it, HTTPS and HTTP-to-HTTPS redirect are disabled. Do not commit passwords, credentials, state files or plans.

## Completion standard

A task is complete only when every PDF acceptance criterion has repeatable command/output evidence. Local tests do not prove AWS deployment. Preserve existing I1/I2/I3 resources and state; do not recreate or destroy them as part of another task. Apply one task at a time, capture screenshots/evidence, and tear down cost-bearing lab resources after verification.
