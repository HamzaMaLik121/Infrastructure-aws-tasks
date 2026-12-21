# Context for future sessions

Last checked: 2026-12-21. Account `418059030300`, caller `arn:aws:iam::418059030300:user/mac`.

## Rules

- Do not run `terraform apply`, `destroy`, `build.sh`, or `teardown.sh` unless the user asks.
- Do not overwrite live state for I1 or I2. Do not touch users `mac`, `ec2`, `shoplite-github-deploy`, bucket `hamza-guestbook-offsite-backups`, or instance `CloudNexus`.
- Keep I1 in `us-east-1`. New work uses `ap-south-1`. C4 DR copy uses `ap-southeast-1`. `us-west-2` is only the Global Accelerator alias.
- Do not delete files listed in `docs/GAP-REPORT.md` without user approval.
- No secrets, state, plans, or tfvars in chat or commits.
- Write brief, simple English (ASD-STE100 style).

## State of the repo

- Code is aligned to the PDF. See `docs/WORK-LOG.md` and `docs/GAP-REPORT.md`.
- `terraform fmt -check` and `validate` pass for all 23 Terraform roots.
- Applied: I1, I2 (live, keep state). Action done: I7 offboarding. Not applied: everything else, including I3.
- Optional cleanup items 14-17 in `docs/GAP-REPORT.md` still await user approval. Items 1-13 are deleted.
- Each Terraform task `main.tf` has a header comment: title, what it does, status, how to build and save evidence. I7, I8, N1, N9 have no `main.tf` (scripts only).

## Bulk apply

- `./apply-all.sh` applies all ready tasks in order (N1, I3, N2, N3, N4, N5, I5, N8, C1-C9, plus X1 if `TF_VAR_db_password` is set). It skips I1, I2, I7, I4, I6, I8, N6, N7, N9 with reasons. `--dry-run` and `--list` change nothing. Log: `docs/apply-all-<timestamp>.log`.

## Capstone app (`capstone/rahbar-api/server.py`)

- Web dashboard at `/`: KPI cards, 7-day chart, status filters, shipment table, detail drawer with timeline, new-shipment form, advance status.
- Dummy shipment data in memory (resets on restart; each instance has its own copy).
- API: `/api/v2/shipments`, `/api/v2/shipments/{id}`, `POST /api/v2/shipments`, `POST /api/v2/shipments/{id}/advance`, `/api/v2/stats`, `/api/v2/cities`, `/api/v2/quote`, `/api/v2`.
- Old routes kept: `/health`, `/api/v1/status`, `/api/v2/status` (500 when `APP_BAD_RELEASE=true`), `/release`, `/db/health`, `/photos`, `/slow`.
- Check: `./scripts/capstone-local-check.sh` passes.
- Module `rahbar-platform` uploads `server.py` to the logs bucket as `app/server.py` and the instance downloads it at boot (user data is too small for the app). Instance role reads `logs/app/*`.

## Live AWS state (read-only check)

- IAM groups: `I2-CTO-Admins`, `I2-Developers`, `I2-DevOps-Contractor`, `I2-Finance`, `I2-Auditors`.
- Users: `assignment`, `developer-01..04`, `devops-contractor`, `finance-manager`, `auditor-01/02`, plus unrelated `ec2`, `mac`, `shoplite-github-deploy`.
- Root MFA on, root keys off. No IAM user has MFA enrolled.
- No I3 roles or bucket.
- Only default VPCs in `ap-south-1` and `ap-southeast-1`.
- I1 CloudTrail `i1-account-trail` is live in `us-east-1`.
- N6 VPC Block Public Access in `ap-south-1`: `default-state`, `off`.

## Next steps

1. Apply tasks one by one. Read the task `README.md` and `design.md`, run `./build.sh` (plan only), review cost, apply by hand, capture output in `tasks/<ID>/evidence/` and screenshots per `docs/screenshot-register.md`, then `./teardown.sh` for billable tasks.
2. Suggested order: Core (I2 MFA + access matrix, I7 closure, N1, N2, N4, N5, C1, C2, C4), then Advanced (I5, N3, N6, N7, N8, C3, C5-C8), then Challenge (I6, I8, N9, C9), then X1.
3. N2 must be applied before N3/N4/N6/N7/N8. N3 and N5 test go in the same sitting. Restore N6 BPA to `default-state`/`off` after the test.
4. Needed inputs: `TF_VAR_db_password` (X1), ACM cert ARN in `ap-south-1` (C8/X1), `vendor_account_id` (I4), `benchmark_subnet_id` (C3). I6 and I8 run in the instructor sandbox. I4 and N9 need the partner.
5. C5 plan after the S3 app upload: 54 add. C6-C9 and X1 plans were not re-run and will also be +1 (S3 object).
