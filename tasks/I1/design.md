# I1 — Design record: Secure the account before anyone joins

**Level:** Core
**Status:** Applied and verified in the lab (preserved).

## Problem in my own words

The CTO opened a new AWS account with a personal email and uses the root user for daily work. Before adding people or workloads, I must protect root, set a password baseline, make actions visible, alert on root use, watch for public resources, and warn about spend.

## Requirements and constraints

- Root has MFA and no access keys.
- Root use is logged and sends a notification that a person receives.
- Daily admin work uses a named non-root identity.
- Account-level public access protection exists and shared resources are reviewed.
- A monthly budget alert reaches the finance manager.
- Everything is tagged `Project=bootcamp`, `Owner=Hamza`, `Env=lab`.

## Options considered

| Option | How it works | Benefits | Cost / resilience / operational trade-offs |
|---|---|---|---|
| A — Root hardening + IAM admin identity + CloudTrail/EventBridge/SNS + S3 public access block + Budget | Root holds MFA only; named IAM user does daily work; CloudTrail records management events; EventBridge rule on root `ConsoleLogin` publishes to SNS; Budget alerts at 80% actual spend | Works in one Free-plan account; simple; no org needed | CloudTrail S3 storage and small service costs; IAM users do not scale to 100 staff; root recovery needs a written process |
| B — IAM Identity Center as the only admin path | Workforce SSO and permission sets | Best long-term human access model | Needs AWS Organizations / paid plan for this course; cannot be built in this account |
| C — Third-party CSPM tool | External scanner reports public resources and findings | Rich dashboards | Extra vendor, cost and credentials; does not set the account baseline itself |

## Chosen design

Option A, managed by Terraform in `tasks/I1`:

- Root: MFA active, no root access keys (`aws iam get-account-summary` shows `AccountMFAEnabled=1`, `AccountAccessKeysPresent=0`). Root credentials stay with the CTO in a password manager; recovery is a written break-glass process.
- Password policy (`modules/iam`): minimum 14 characters, upper/lower/number/symbol required, users may change password, **no forced periodic expiry** (current NIST/ AWS guidance says length and MFA matter more than rotation).
- Named admin: IAM user `assignment`, member of `I2-CTO-Admins` (I2), has AdministratorAccess through the group. The direct AdministratorAccess attachment was removed, so there is no direct user permission.
- Audit: multi-region CloudTrail trail `i1-account-trail` with log-file validation into private versioned bucket `i1-cloudtrail-<account>-us-east-1`.
- Root alert: EventBridge rule `i1-root-console-login-alert` → SNS topic `i1-root-login-alerts` → email subscription.
- Public exposure discovery: S3 account public access block (all four settings true) plus the resource-sharing audit in `i1-final-audit.sh` (RAM, S3, snapshots/AMIs, ECR, Lambda, SNS, SQS policies).
- Spend: monthly Cost Budget `i1-monthly-account-cost`, USD 25, 80% actual-spend email alert to the finance/security mailbox.

## Why this option

It meets every I1 acceptance criterion in this account without AWS Organizations. Root stays out of daily use, root use is visible, public-sharing checks are repeatable, and the budget alert is in place.

## What I give up

- One named IAM admin user is fine for now but weak at 100 staff; IAM Identity Center is the future answer.
- CloudTrail adds S3 storage cost and a small management overhead.
- A budget alert is not a hard cap.
- Root recovery depends on a documented process, not automation.

## Cost

- CloudTrail first trail: management events free; S3 storage for logs is small (estimate under USD 1/month at lab volume).
- SNS email notifications: free tier.
- AWS Budgets: first two budgets free.
- Account public access block: free.

## Validation and rollback

- `terraform plan` in `tasks/I1` shows no changes against the live account.
- `./i1-final-audit.sh` collects root/account, password policy, public access, sharing inventory and budget evidence.
- Root login must be tested end to end and the email receipt saved in `evidence/`.
- Do not run `terraform destroy` casually: it removes the trail, bucket, alerts and budget. The IAM user has `prevent_destroy`.

## Region and tags

This task is already applied in `ap-south-1`'s account but its CloudTrail/SNS/budget resources live in `us-east-1` (global-ish sign-in alert home region). Changing the provider region would replace live resources, so the region is intentionally kept at `us-east-1` with a comment. New resources use `Project=bootcamp`, `Owner=Hamza`, `Env=lab`.
