# Gap report — AWS Architecture Tasks repo vs assignment

Date: 2026-12-21
Account checked (read-only): `418059030300`, caller `arn:aws:iam::418059030300:user/mac`.
Regions checked read-only: `ap-south-1`, `ap-southeast-1`, `us-east-1`.

## Live AWS cross-check (before edits)

| Area | Live state | Repo / Terraform state | Difference found |
|---|---|---|---|
| IAM groups | `I2-CTO-Admins`, `I2-Developers`, `I2-DevOps-Contractor`, `I2-Finance`, `I2-Auditors` exist | `tasks/I2/groups.tf` defines the same five groups | None |
| Group policies | Same six local policies plus AWS-managed `AdministratorAccess`, `SecurityAudit`, `Billing` attached as in `tasks/I2/policies.tf` | Matches | None |
| IAM users | `assignment`, `developer-01..04`, `devops-contractor`, `finance-manager`, `auditor-01/02` exist and are tagged `Project=bootcamp`, `Owner=Hamza`, `Env=lab`, `Task=I2` | `tasks/I2/users.tf` | None, except the contractor is not in the group (I7 offboarding). `tasks/I2` was going to re-add `devops-contractor`; fixed with `contractor_active=false` so plan is now no-change. |
| Direct permissions | `assignment` has no direct policies; it gets `AdministratorAccess` through `I2-CTO-Admins` | Direct attachment removed from `tasks/I1/assignment-user.tf` | Fixed: direct `AdministratorAccess` was detached and I1 was updated so it is not re-added. |
| MFA devices | Root has MFA (`AccountMFAEnabled=1`); **no IAM user has an MFA device** (`list-mfa-devices` = 0 for all users) | I2 MFA deny policy attached to all groups | MFA policy exists, but users still need to enroll devices before console/CLI tests can pass. |
| Root | No root access keys (`AccountAccessKeysPresent=0`) | I1 | Matches |
| Password policy | 14 chars, upper/lower/number/symbol, no expiry | `modules/iam` via I1 | Matches |
| S3 public access block | All four settings true | I1 | Matches |
| I1 CloudTrail/SNS/Budget | `i1-account-trail`, `i1-root-login-alerts`, `i1-monthly-account-cost` USD 25 exist in `us-east-1` | `tasks/I1` | `terraform plan` = no changes. I1 stays in `us-east-1`; changing region would replace live resources. |
| I3 resources | **No I3 roles, no I3 bucket, no I3 instances** exist; I3 state has no resources | `tasks/I3` Terraform exists | I3 is not deployed right now. Terraform plan = 28 to add, 0 destroy. |
| I7 contractor | Login profile missing, no keys, no group memberships | I7 evidence shows offboarding done | Matches. I3-style workload roles are absent, so I7 "workload roles still work" check cannot pass until I3 is applied. |
| N2-N8 VPC resources | Only default VPCs exist in all three regions; no `N2-mumbai-dev` VPC | Terraform exists but not applied | N3/N4/N6/N7/N8 plans need N2 applied first. |
| VPC Block Public Access | `ap-south-1`: `State=default-state`, `InternetGatewayBlockMode=off` | N6 not applied | Original state is off; must be restored to off after N6 test. |
| ECR/S3 extra items | Buckets `hamza-guestbook-offsite-backups`, `i1-cloudtrail-...`; EC2 instance `CloudNexus` in `us-east-1`; IAM users `ec2`, `mac`, `shoplite-github-deploy` | Not part of this assignment | Pre-existing/unrelated; do not change. |

## Track I — IAM and access design

| Task | Requirement in assignment | Where it is in my repo | Status | What to fix |
|---|---|---|---|---|
| I1 | Root MFA + no root keys, named non-root admin, root-use alert, public-sharing inventory, monthly budget | `tasks/I1/*.tf`, `i1-final-audit.sh`, `evidence/` | done (live, no-change plan) | Removed hard-coded account ID/topic/email from audit script. Root-login-to-email end-to-end receipt still needs capture. Keep provider in `us-east-1` (already applied). Direct `AdministratorAccess` removed from `assignment`. |
| I2 | Groups, no direct permission, MFA, role scopes, access matrix | `tasks/I2/*.tf`, `evidence/access-matrix.md` | partial (applied, evidence incomplete) | Fixed Terraform so it does not re-add offboarded contractor; plan now shows no changes. Direct `AdministratorAccess` was removed from `assignment`; CTO admin now comes from the group. Missing: all IAM users need MFA devices enrolled; finish 12+ action tested matrix. |
| I3 | Three workload roles, exact S3 prefixes, no long-lived credentials, policy validator | `tasks/I3/main.tf`, `policies/*.json`, `test-access.sh`, `build.sh` | partial (validated, not deployed) | Region changed to `ap-south-1`; Owner `HamzaAli` replaced with `var.owner`; default tags added; README hard-coded account/bucket removed; stale evidence updated to re-capture after apply. Run `build.sh`, review plan (28 add), apply later, capture evidence. |
| I4 | Vendor cross-account role, ExternalId, no IAM users/keys, CloudTrail identity | `tasks/I4/main.tf`, `verify-partner-role.sh` | partial | Region changed to `ap-south-1`. Plan needs `vendor_account_id` and `external_id` (partner required). No live role; evidence pending. |
| I5 | One shared ABAC policy per squad, tag-based isolation | `tasks/I5/main.tf` | partial | Region changed to `ap-south-1`. Plan = 2 add. Needs apply and squad matrix evidence. |
| I6 | Contractor delegated admin with permissions boundary, 7+ escalation attempts denied | `tasks/I6/main.tf` | partial | Region changed to `ap-south-1`. Plan needs `contractor_username` and `workload_bucket_arn`; must run in instructor sandbox, not this account. |
| I7 | Access review, unused permissions, offboarding, workload roles still work | `tasks/I7/*`, `evidence/*` | partial | Offboarding is done (no login, no keys, no groups). Scripts default to `ap-south-1`. Workload-role regression depends on I3 being applied; reviewer sign-off remains. |
| I8 | Six incident fixes with symptom/root cause/fix evidence | `tasks/I8/*` | partial | `diagnose.sh` default changed to `ap-south-1`. Needs instructor broken fixtures; no live setup. |

## Track N — VPC and networking

| Task | Requirement in assignment | Where it is in my repo | Status | What to fix |
|---|---|---|---|---|
| N1 | Non-overlapping five-year address plan, 3 AZs × 3 tiers, /20 app | `tasks/N1/network-plan.csv`, `subnet-plan.csv`, `check-overlap.py`, `design.md` | done (design); evidence run not repeated | Region wording updated to `ap-south-1`/`ap-southeast-1`. I did not run `build.sh` (rule). Run `./build.sh` to capture PASS output. |
| N2 | Mumbai dev VPC, 9 subnets, routes, no public IP default | `tasks/N2/*.tf` | partial (validated) | Region default changed to `ap-south-1`. Plan = 28 add, 0 destroy. Needs apply and CLI evidence. |
| N3 | NAT egress for app, DB isolated, fixed allowlist IPs | `tasks/N3/*.tf`, `test-egress.sh` | partial (validated) | Region/script default changed to `ap-south-1`. Plan blocked until N2 exists (lookup `N2-mumbai-dev`). Regional NAT design documented. Billable; same-day teardown. |
| N4 | SG/NACL matrix, blocked attacker range, Flow Logs, no DB internet route | `tasks/N4/main.tf` | partial (validated) | Tightened database NACL egress from `0.0.0.0/0` to VPC `10.0.0.0/16` only; other tiers keep internet egress. Region changed. Plan blocked until N2 exists. Evidence pending. |
| N5 | SSM admin access, no admin port open, named session log | `tasks/N5/main.tf`, `lookup-sessions.sh` | partial (validated) | Region/script default changed. Plan = 7 add, 0 destroy. Needs app instance with profile after C1/N2. |
| N6 | Account-level VPC Block Public Access, restore original, test fixture | `tasks/N6/main.tf`, `test-fixture.tf`, enable/restore scripts | partial | Scripts default changed. Live BPA is `default-state`/`off`; restore script must return it to that. Plan blocked until N2 exists. Fixture intentionally has `8080` open to `0.0.0.0/0` (not an admin port). |
| N7 | TGW for dev/prod/shared/partner, DNS, isolated route tables | `tasks/N7/main.tf` | partial (validated) | Region changed; plan blocked until N2 exists. Billable; 4 VPCs; evidence pending. |
| N8 | Public IPv4 inventory, outbound-only IPv6 | `tasks/N8/main.tf`, `test-ipv6.sh`, `evidence/` | partial | Region/script default changed; plan blocked until N2 exists. Evidence folder has 104 files across many regions (`us-west-2`, `ca-central-1`, etc.) — noisy, prune to `ap-south-1` and required regions. |
| N9 | Three partner faults found and fixed | `tasks/N9/*.sh`, `automation-plan.md` | partial | Scripts default changed to `ap-south-1`. Partner required; evidence pending. |

## Track C — EC2, EBS, Auto Scaling, load balancing

| Task | Requirement in assignment | Where it is in my repo | Status | What to fix |
|---|---|---|---|---|
| C1 | IMDSv2 + EBS encryption defaults, deny insecure launch, Config tags | `tasks/C1/main.tf`, `design.md` | partial (validated) | Region changed to `ap-south-1`; design text updated. Plan = 12 add, 0 destroy. Needs apply and Config evidence. |
| C2 | Release pointer (SSM + S3), boot-to-healthy evidence, last 3 releases | `tasks/C2/main.tf` | partial (validated) | Region changed. Plan = 9 add. Needs apply and timing evidence. |
| C3 | EBS type/instance comparison, online ModifyVolume, fio results | `tasks/C3/main.tf`, `evidence/` | partial (validated) | Region changed. Plan = 2 add. `benchmark_subnet_id` must be set to run optional benchmark host; delete volumes after evidence. |
| C4 | Daily×7 + weekly×4 backups, cross-region copy `ap-southeast-1`, restore drill | `tasks/C4/main.tf`, `design.md`, `evidence/restore-drill.md` | partial (validated) | Region changed to `ap-south-1`; DR copy stays `ap-southeast-1`. Plan = 7 add. Restore drill pending. |
| C5 | Nightly curve, 5× rush, scheduled campaigns, job capacity | `tasks/C5/main.tf`, module | partial (validated) | Region changed. Plan = 53 add (module now adds private app subnets + 3 NAT + EIP). `vpc_zone_identifier` moved to private app subnets. Needs k6 evidence. |
| C6 | Graceful launch/termination, log upload, drain, scaling speed | `tasks/C6/main.tf`, module | partial (validated) | Region changed. Plan = 51 add. Evidence pending. |
| C7 | Canary release with automatic rollback, 90% capacity | `tasks/C7/main.tf`, module | partial (validated) | Region changed. Plan = 59 add. Auto-rollback Lambda/Alarm/EventBridge present. Evidence pending. |
| C8 | HTTPS redirect, v1 paths, stable allowlist IPs (GA), canary, drain | `tasks/C8/main.tf`, module | partial (validated) | Region changed; `certificate_arn` needed in `ap-south-1` for HTTPS tests. Plan = 54 add. Global Accelerator alias kept in `us-west-2` with comment (only control-plane endpoint). Evidence pending. |
| C9 | AZ failure game day runbook, k6 phases, recovery | `tasks/C9/main.tf`, `runbook.md` | partial (validated) | Region changed. Plan = 51 add. Instructor-announced failure needed. Evidence pending. |

## Capstone

| Task | Requirement in assignment | Where it is in my repo | Status | What to fix |
|---|---|---|---|---|
| X1 | Combined architecture, traceability, cost, clean build/teardown, review defense | `tasks/X1/*`, `modules/rahbar-platform` | partial (validated) | Region changed to `ap-south-1`. Plan = 71 add, 0 destroy (needs `TF_VAR_db_password`; I used a plan-only dummy value). Module now uses private app subnets, no public IPs on app, 3 NAT gateways, RDS `multi_az=true`. Needs ACM cert, clean build evidence, teardown check for `Project=bootcamp`, and review. |

## Hard-coded IDs

- `tasks/I1/i1-final-audit.sh` — removed hard-coded account ID `418059030300`, SNS topic ARN and email; now uses `aws sts get-caller-identity`. Region stays `us-east-1` by default via `AWS_REGION` override because I1 is applied.
- `tasks/I3/README.md` — removed hard-coded account ID and bucket name.
- `tasks/I3/evidence/access-matrix.md` — stale bucket name marked for re-capture.
- `tasks/I1/main.tf` — bucket name includes `us-east-1` text but account ID is dynamic; intentionally tied to the applied `us-east-1` bucket.
- No hard-coded account IDs or full ARNs remain in active `.tf`/`.sh` files (grep clean).
- `tasks/I3/main.tf` still has fixed design CIDR `172.31.240.0/24` for the private subnet (a design value, not an AWS resource ID).

## Missing tags

- **I1 live resources**: CloudTrail, S3 bucket, SNS topic, EventBridge rule, budget, IAM user have no `Project/Owner/Env` tags. Adding provider `default_tags` would change live resources in place; plan is currently clean, so this is left as a finding, not applied blindly.
- **I2 groups/policies**: users are tagged, groups/policies are not. IAM group/policy tagging can be added in a reviewed change.
- **I3**: fixed `Owner = "HamzaAli"` on four resources to `var.owner` and added provider `default_tags`.
- Other Terraform roots use provider `default_tags = { Project, Owner, Env }` and/or explicit tags. Tag policies cover the three required keys.

## Region mistakes

- All non-applied task roots and scripts changed from `us-east-1` to `ap-south-1`.
- `ap-southeast-1` is used only for the C4 disaster-recovery backup vault/copy and N1 Singapore plan.
- `us-west-2` remains only in the `aws.global` provider alias for Global Accelerator (the control-plane API exists only there); commented in each provider file and in docs.
- **I1 remains `us-east-1`** because it is already applied there and a region change would replace the live CloudTrail trail, S3 bucket, SNS topic and EventBridge rule. Flagged for a deliberate migration decision.
- `tasks/N8/evidence/` contains collected outputs from other regions (`us-west-2`, `ca-central-1`, etc.); these are audit evidence, not deployed resources, but should be pruned.

## Rule violations checked

| Rule | Finding |
|---|---|
| VPC endpoints used | None found in `.tf` files. |
| Admin ports open to `0.0.0.0/0` | None. ALB SGs allow only 80/443 to `0.0.0.0/0`. N6 test fixture opens 8080 (non-admin) intentionally to prove VPC BPA. I3 SG has egress only, no ingress. |
| DB tier with internet route | None. N2/module DB route tables are local-only. N4 database NACL egress was `0.0.0.0/0`; fixed to VPC-only. Module RDS DB SGs allow VPC only. |
| Public IPs outside public tier | `modules/rahbar-platform` app ASGs were in public subnets with `associate_public_ip_address=true`; fixed: added private app subnets, disabled public IPs, added 3 NAT gateways, moved ASGs to app subnets. N6 fixture public IP is intentional test. |
| Untagged launches / IMDSv2 / encryption | C1 covers region defaults + Config REQUIRED_TAGS. Module launch templates require IMDSv2 and encrypted gp3. |
| RDS AZ resilience | Module RDS was `multi_az=false`; changed to `true` to meet the AZ-failure business requirement. |

## Unnecessary or duplicate files

Deleted on 2026-12-21 with user approval (verified gone):

1. `modules/rahbar-platform/main.tf.backup-20261221-012246` — deleted
2. `modules/rahbar-platform/main.tf.backup-20261221-015611` — deleted
3. `tasks/C5/main.tf.backup-20261221-015611` — deleted
4. `tasks/C6/main.tf.backup-20261221-015611` — deleted
5. `tasks/C7/main.tf.backup-20261221-015611` — deleted
6. `tasks/C8/main.tf.backup-20261221-015611` — deleted
7. `tasks/C9/main.tf.backup-20261221-015611` — deleted
8. `tasks/X1/main.tf.backup-20261221-015611` — deleted
9. `tasks/I1/i1-final.tfplan` — deleted
10. `tasks/I2/tfplan` — deleted
11. `tasks/I3/tfplan` — deleted
12. `tasks/I3/terraform.tfstate` and `terraform.tfstate.backup` — deleted (state had 0 resources; no live I3 resources exist)
13. `.DS_Store` — deleted

Still present; ask the user before removing:

14. `tasks/I1/terraform.tfvars` — optional remove; contains local budget/email settings and is already gitignored. Keep it if you still plan locally.
15. `scripts/cleanup-unused-task-scaffolds.sh` and `scripts/remove-duplicate-i2-readme.sh` — one-off helpers already served their purpose; optional remove.
16. `IMPLEMENTATION-PLAN.md`, `FINAL-IMPLEMENTATION-REPORT.md`, `DELIVERABLE-MANIFEST.md` — packaging-era summaries now partly outdated; optional remove or archive.
17. `tasks/N8/evidence/public-ipv4/*` folders for regions other than `ap-south-1`/`ap-southeast-1` — optional prune.

After deletion: `terraform fmt -check -recursive` clean; `terraform validate` passes for I1, I2 and I3; no file references the deleted artifacts.

## Secret-leak risks

- `tasks/I1/terraform.tfvars` (email/budget) — local only; never commit. It is in `.gitignore`, but this folder is not a Git repo yet.
- `tasks/I1/terraform.tfstate` and `terraform.tfstate.backup` — contain the PGP-encrypted login profile and resource data. Must not be committed or printed. Keep only while I1 is managed.
- `tasks/I2/terraform.tfstate` — state for live IAM resources. Must not be committed.
- `tasks/I3/terraform.tfstate.backup` (59 KB) — stale state backup; remove with I3 state files after confirmation.
- `.tfplan`/`tfplan` files can contain sensitive values (e.g. X1 DB password if planned with real value). Remove leftovers; never commit.
- `capstone/rollback/rollback.zip` is an intentional deployment artifact, not a secret.
- `tasks/I1/i1-final-audit.sh` no longer contains the notification email.
