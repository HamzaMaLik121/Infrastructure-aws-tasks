# Context for future sessions

Last checked: 2026-12-22 (after apply). Account `418059030300`, caller `arn:aws:iam::418059030300:user/mac`.

## Rules

- Do not run `terraform destroy`, `teardown.sh`, or change live I1/I2 state unless the user asks.
- Do not touch users `mac`, `ec2`, `shoplite-github-deploy`, bucket `hamza-guestbook-offsite-backups`, or instance `CloudNexus`.
- Keep I1 in `us-east-1`. New work uses `ap-south-1`. C4 DR uses `ap-southeast-1`.
- Do not delete files listed in `docs/GAP-REPORT.md` without user approval.
- No secrets, state, plans, or tfvars in chat or commits.
- Write brief, simple English (ASD-STE100 style).

## State of the repo

- Git remote: `git@github.com:HamzaMaLik121/Infrastructure-aws-tasks.git`. Branches `main`, `dev`, `staging`, `prod` at first commit. Local changes after that are not pushed yet.
- `.gitignore` excludes `.terraform/`, state, tfvars, plans, apply logs.
- `./apply-all.sh` applies N1, I3, N2, N7, N3, N4, N5, I5, N8, C1-C9, plus X1 if `TF_VAR_db_password` is set. Logs to `docs/apply-all-*.log`. `--dry-run` and `--list` change nothing.
- Optional cleanup items 14-17 in `docs/GAP-REPORT.md` still await user approval. Items 1-13 are deleted.
- Each Terraform task `main.tf` has a header comment. I7, I8, N1, N9 are script-only.

## Applied on AWS (2026-12-22)

- Live before: I1, I2. Action done: I7.
- Applied now (19): I3, I5, N1, N2, N3, N4, N5, N7, N8, C1, C2, C3, C4, C5, C6, C7, C8, C9, X1.
- Not applied (5): I4 (partner account), I6 (instructor sandbox), I8 (instructor fixtures), N6 (region-wide BPA test, restore after), N9 (partner fault injection).

### Live resources (ap-south-1 unless noted)

- VPCs: 5 of 5 quota used - default, `N2-mumbai-dev` (`vpc-06ba95fbb45bce509`), `N7-prod`, `N7-shared`, `N7-partner`. Do not create more VPCs without a quota increase.
- EIPs: 4 user allocations (I3 NAT 1, N3 regional NAT 3). ALB public addresses are service-managed.
- NAT gateways: `I3-nat-gateway`, `N3-regional-nat`.
- EC2: 8 running `t3.micro` (C5 1, C6 1, C7 2, C8 2, C9 1, X1 1) and 3 stopped I3 instances. vCPU quota is 16; all 16 vCPU used. Quota increase to 64 requested (`CASE_OPENED`).
- ALB health `/health` returns 200 for C5-C9 and X1.
- X1 RDS: `bootcamp-x1-capstone-pg-53ab2cbbfbe625567a1dbdcfe3`, Multi-AZ true, Postgres 16.16, backup retention 1, available.
- C4 DR backup vault `bootcamp-c4-dr` in `ap-southeast-1`.
- N7 Transit Gateway and 4 VPCs applied.
- I3 instances are stopped to stay under the 16 vCPU limit. Start them later after tearing down a module task.

## Changes made to make apply work

- `modules/rahbar-platform`: added `shared_vpc_id` and `shared_subnet_base_cidr`. When set, the module reuses the N2 VPC and its public/app route tables and does not create VPC, IGW, EIPs, NAT gateways, or public/app route tables. C5-C9 and X1 now use this mode with /20 blocks `10.0.128.0/20` to `10.0.208.0/20`. No new VPC or EIP was created.
- Module ASG min sizes use `min(2, stable_desired)` and `min(1, canary_desired)` so desired 0/1 works.
- Module RDS: `backup_retention_period = 1` (Free plan max), `engine_version = "16.16"` (16.4 not in ap-south-1).
- C5-C9/X1 desired counts reduced for the 16 vCPU limit: C5 1+0, C6 1+0, C7 1+1, C8 1+1, C9 1+0, X1 1+0. Instance type stays `t3.micro` (t2.micro blocked by Free plan). Canary weight 0 for C5, C6, C9, X1.
- C7 and C8: Global Accelerator cannot be used (`SubscriptionRequiredException`, Free plan) so `enable_global_accelerator = false`. C8 and X1 have no ACM certificate ARN, so they run HTTP only.
- C5 recurrence fixed to 5-field AWS ASG cron: `"0 8 * * MON-FRI"` and `"0 18 * * MON-FRI"`.
- C1 required-tags Config rule uses `tag1Key`, `tag2Key`, `tag3Key`.
- N8 output uses `[for r in aws_route.app_ipv6_default : r.route_table_id]`.
- Capstone app: logging falls back to stderr when the log file is not writable (Docker non-root user). `docker compose up -d --build` works; `http://localhost:8080/health` returns healthy.
- Capstone app PostgreSQL storage (2026-12-22): when `DB_HOST` is set, `server.py` creates table `shipments(id text primary key, data jsonb)` and saves create/advance there; without `DB_HOST` it uses in-memory dummy data. Local check passes. X1 real URL: http://bootcamp-x1-capstone-alb-1983049490.ap-south-1.elb.amazonaws.com/ . New `server.py` was copied to the X1 logs bucket `app/server.py` and the X1 instance was restarted through SSM. Verified: `/db/health` connected, created `RB-2026-1057`, advanced to `Picked up`, restarted service, shipment still present (17 shipments). C5-C9 still use in-memory dummy data. Terraform X1 plan will show the S3 etag update; do not apply with a different db_password (RDS password would change).

## Next steps

1. User takes screenshots. Guide: `docs/screenshot-guide.md`. Take shots before any teardown.
2. Costly resources running now: 6 ALBs, 8 EC2, 2 NAT gateways, X1 RDS Multi-AZ, C4 backup vaults, C3 volumes, I3 stopped instances/EBS. Tear down cost tasks after screenshots with `cd tasks/<ID> && ./teardown.sh`.
3. Tear down in order: C5-C9 and X1 first (they use N2 VPC), then N3/N4/N8, then optionally N2/N7. Keep I1/I2 state untouched.
4. Start I3 instances when vCPU is free if I3 screenshots need them running.
5. Remaining tasks: I4/N9 need partner, I6/I8 need instructor sandbox, N6 is a guarded BPA test (snapshot, enable, test, restore to `default-state`/`off`, needs `PUBLIC_SUBNET_IDS`).
6. C8/X1 HTTPS and Global Accelerator need an upgraded AWS plan plus an ACM cert ARN; X1 RDS is Multi-AZ with retention 1 for now.
7. Push local changes to GitHub if the user asks.
