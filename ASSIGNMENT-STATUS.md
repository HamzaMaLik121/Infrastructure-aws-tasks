# Assignment status — AntonX AWS Architecture Tasks

## Existing AWS-account work (preserve)

| Task | Last recorded status | Important handling |
|---|---|---|
| I1 | Applied and previously verified | Preserve state/resources. Confirm root MFA/key absence, root-login email delivery, external sharing inventory and budget alert evidence. Empty `assignment-public-key.asc` must not be used to recreate a login profile. |
| I2 | IAM users, groups, policies and memberships created/applied | Preserve identities and state. Complete/reconfirm access matrix, MFA CLI denial, auditor object-data denial, finance billing-only access and production-denial evidence. |
| I3 | Terraform written and validated; no I3 roles or S3 bucket exist in the live account right now | Review the plan and apply when ready; evidence must be captured after apply. |
| I7 | Contractor console login removed and group membership removed; evidence inventory collected | Preserve audit evidence. Complete reviewer sign-off and final post-offboarding evidence; zero service-last-accessed results do not prove lifetime non-use. |

## New compute and capstone implementation in this package

C1-C9 and X1 now have Terraform implementations or task-specific module configurations, design records, diagrams, build/teardown scripts, evidence checklists, and the Rahbar demo API/job/rollback assets. C5-C9 and X1 reuse `modules/rahbar-platform` to avoid divergent network and release implementations.

**Local checks already performed:** all shell scripts pass `bash -n`; Rahbar API tests pass (health, v1/v2 compatibility, release, slow request); checkpoint/restart job test passes. On the Mac, `terraform fmt`, `init -backend=false` and `validate` pass for every task root, and safe plans were run for I1, I2, I3, I5, N2, N5, C1-C9 and X1 (I1/I2 plan = no changes). See `docs/WORK-LOG.md` for the full command list. Docker image build and k6 load test have not been run here.

**Not yet verified:** any AWS apply or acceptance evidence for the non-applied tasks (I3, I4, I5, I6, N2-N9, C1-C9, X1). Plans for I4 and I6 need required inputs; plans for N3/N4/N6/N7/N8 need N2 applied first. Run one task at a time and review each plan before applying.

## Explicit deployment inputs / remaining acceptance evidence

- X1 requires `TF_VAR_db_password` set securely in the shell; never commit it or put it in a shared tfvars file.
- C8 and X1 HTTPS acceptance requires a validated ACM certificate ARN in `ap-south-1`. Without it, the stack deliberately runs in HTTP lab mode and does not satisfy HTTPS acceptance.
- C3 fio benchmark requires `benchmark_subnet_id` set to a subnet in the same AZ as the test volumes; terminate the benchmark host and delete volumes after evidence capture.
- C4 restores, C5/C6 load and drain tests, C7 canary rollback, C8 TLS/canary/Global Accelerator tests, C9 approved AZ game day and X1 clean build/teardown require actual AWS deployment and evidence. No evidence is fabricated.
- The shared `rahbar-platform` module (used by C5-C9 and X1) now places app instances in private app subnets with no public IPs, uses three NAT gateways for outbound access, and sets RDS `multi_az=true`. The PostgreSQL tier is isolated and `publicly_accessible=false`.

## Grading priorities

- Core: I1, I2, I3, I7, N1, N2, N4, N5, C1, C2, C4.
- Advanced: I4, I5, N3, N6, N7, N8, C3, C5, C6, C7, C8 (at least 8).
- Challenge: I6, I8, N9, C9 (at least 2).
- Capstone: X1 — all criteria.
- Design questions: 15 across three tracks.

## Region and tags

The PDF region is `ap-south-1`; all non-applied tasks and scripts default to `ap-south-1`. Existing I1 resources stay in `us-east-1` because I1 is already applied and a region change would replace live resources. C4's required disaster-recovery copy destination is `ap-southeast-1`. The `us-west-2` provider alias is only the Global Accelerator control-plane endpoint. New resources use `Project=bootcamp`, `Owner=Hamza`, `Env=lab`.
