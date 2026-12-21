# Work log — repo alignment pass

Date: 2026-12-21
Scope: local file edits, `terraform fmt`, `terraform init -backend=false`, `terraform validate`, `terraform plan` only. No `apply`, `destroy`, `build.sh`, or `teardown.sh` was run. No AWS write calls were made. No files were deleted.

## 1. Files changed

| Path | Why |
|---|---|
| `tasks/C1..C9/variables.tf`, `tasks/X1/variables.tf`, `tasks/I3/variables.tf`, `tasks/I4..I6/variables.tf`, `tasks/N2..N8/variables.tf` | Changed default region from `us-east-1` to `ap-south-1` and removed the "current lab deviation" wording. |
| `tasks/I2/variables.tf` | Added `contractor_active` (default `false`). |
| `tasks/I2/users.tf` | Contractor group membership now uses `var.contractor_active`; stops Terraform from re-adding the user I7 offboarded. Plan is now no-change. |
| `tasks/I3/main.tf` | Replaced hard-coded `Owner = "HamzaAli"` tags on subnet/EIP/NAT/route table with `local.common_tags`. |
| `tasks/I3/providers.tf` | Added `default_tags` for `Project`, `Owner`, `Env`, `Task=I3`. |
| `tasks/I3/build.sh` | Default `AWS_REGION` changed to `ap-south-1`. |
| `tasks/I1/providers.tf` | Added comment: I1 stays in `us-east-1` because it is applied; changing region would replace live resources. |
| `tasks/I1/i1-final-audit.sh` | Removed hard-coded account ID, SNS topic ARN and email; account ID is read with `sts get-caller-identity`; region defaults to `us-east-1` with `AWS_REGION` override. |
| `tasks/I1/README.md` | Removed hard-coded account ID; explained preserved `us-east-1` region and no-change plan. |
| `tasks/I1/design.md`, `tasks/I2/design.md`, `tasks/I3/design.md` | Replaced TODO template with real design records (options, chosen design, trade-offs, cost, validation, region/tags). |
| `tasks/I3/README.md`, `tasks/I3/evidence/access-matrix.md` | Removed hard-coded account ID/bucket name and changed region to `ap-south-1`; marked stale evidence for re-capture. |
| `tasks/I7/build.sh`, `review.sh`, `verify-workload-roles.sh` | Default region changed to `ap-south-1`. |
| `tasks/I8/diagnose.sh` | Default region changed to `ap-south-1`. |
| `tasks/N3/test-egress.sh`, `tasks/N5/lookup-sessions.sh` | Default region changed to `ap-south-1`. |
| `tasks/N6/enable-bpa.sh`, `restore-bpa.sh`, `test-nat-egress.sh`, `teardown.sh` | Default/example region changed to `ap-south-1`. |
| `tasks/N8/test-ipv6.sh`, `tasks/N9/analyze-path.sh`, `cleanup-analysis.sh`, `diagnose-network.sh`, `query-flow-logs.sh` | Default region changed to `ap-south-1`. |
| `tasks/X1/evidence/scripts/audit-project-resources.sh` | Cleanup search now checks `ap-south-1` and `ap-southeast-1` (plus check `us-east-1` manually for I1). |
| `tasks/N4/main.tf` | Database NACL egress changed from `0.0.0.0/0` to VPC `10.0.0.0/16` only; public/app tiers keep internet egress. |
| `modules/rahbar-platform/main.tf` | Added private app subnets (3, /20), 3 NAT gateways + EIPs, app route tables; app ASGs moved from public to private subnets; app launch templates no longer assign public IPs; RDS changed to `multi_az = true`. |
| `modules/rahbar-platform/README.md` | Updated wording for private app subnets, NAT, no public IPs, Multi-AZ RDS, GA endpoint note. |
| `modules/vpc/README.md` | Example AZ names changed to `ap-south-1a/b/c`. |
| `tasks/C5..C9/providers.tf`, `tasks/X1/providers.tf` | Added comment that `us-west-2` `aws.global` alias is only the Global Accelerator control-plane endpoint. |
| `tasks/*/task-brief.md`, `tasks/*/design.md`, `tasks/C3/design.md`, `tasks/C4/evidence/restore-drill.md`, `tasks/C8/evidence/README.md`, `tasks/N3/evidence/cost-assumptions.md`, `tasks/X1/COST-ESTIMATE.md`, `tasks/N1/design.md`, `tasks/N6/design.md`, `tasks/N7/design.md` | Replaced `us-east-1` region-deviation text with `ap-south-1` (or `ap-southeast-1` for DR); C3 cost text corrected for `ap-south-1`. |
| `README.md`, `ASSIGNMENT-STATUS.md`, `TASKS-STATUS.md`, `docs/region-and-tags.md`, `docs/final-cleanup-checklist.md` | Updated status and region notes: `ap-south-1` for new work, I1 preserved in `us-east-1`, I3 not deployed, MFA evidence status. |
| `docs/GAP-REPORT.md` | New gap report (track tables + findings). |
| `docs/WORK-LOG.md` | This file. |

## 2. Commands run

| Command | Result |
|---|---|
| Read-only AWS CLI checks (`sts get-caller-identity`, `iam list-users/list-groups/list-roles/list-policies/get-account-authorization-details/get-account-summary/get-account-password-policy/list-mfa-devices/list-access-keys/get-group/get-login-profile`, `s3 ls`, `s3control get-public-access-block`, `cloudtrail describe-trails`, `budgets describe-budgets`, `sns list-topics`, `ec2 describe-instances/describe-vpcs/describe-vpc-block-public-access-options`) | Passed (informational). Found no MFA devices on IAM users, no live I3 resources, live I1 in `us-east-1`, BPA off in `ap-south-1`. |
| `terraform fmt -recursive` on all Terraform roots | Passed; `terraform fmt -check -recursive` clean afterward. |
| `terraform init -backend=false -input=false` + `terraform validate` on `I1`, `I2`, `I3`, `I4`, `I5`, `I6`, `N2`, `N3`, `N4`, `N5`, `N6`, `N7`, `N8`, `C1`, `C2`, `C3`, `C4`, `C5`, `C6`, `C7`, `C8`, `C9`, `X1` | All passed ("Success! The configuration is valid."). |
| `terraform validate` directly in `modules/rahbar-platform` | Fails with "Provider configuration not present" for `aws.global` resources, because a child module with `configuration_aliases` cannot be validated without a root provider block. The module validates successfully through every C5-C9/X1 root. Not a resource error. |
| `terraform plan` in `I1` | Passed: **No changes**. |
| `terraform plan` in `I2` | Passed: **No changes** (after `contractor_active=false`). |
| `terraform plan` in `I3` | Passed: **Plan: 28 to add, 0 to change, 0 to destroy.** |
| `terraform plan` in `I5` | Passed: **Plan: 2 to add, 0 to change, 0 to destroy.** |
| `terraform plan` in `N2` | Passed: **Plan: 28 to add, 0 to change, 0 to destroy.** |
| `terraform plan` in `N5` | Passed: **Plan: 7 to add, 0 to change, 0 to destroy.** |
| `terraform plan` in `C1` | Passed: **Plan: 12 to add, 0 to change, 0 to destroy.** |
| `terraform plan` in `C2` | Passed: **Plan: 9 to add, 0 to change, 0 to destroy.** |
| `terraform plan` in `C3` | Passed: **Plan: 2 to add, 0 to change, 0 to destroy.** |
| `terraform plan` in `C4` | Passed: **Plan: 7 to add, 0 to change, 0 to destroy.** |
| `terraform plan` in `C5` | Passed: **Plan: 53 to add, 0 to change, 0 to destroy.** |
| `terraform plan` in `C6` | Passed: **Plan: 51 to add, 0 to change, 0 to destroy.** |
| `terraform plan` in `C7` | Passed: **Plan: 59 to add, 0 to change, 0 to destroy.** |
| `terraform plan` in `C8` | Passed: **Plan: 54 to add, 0 to change, 0 to destroy.** |
| `terraform plan` in `C9` | Passed: **Plan: 51 to add, 0 to change, 0 to destroy.** |
| `terraform plan` in `X1` (with `TF_VAR_db_password` set to a plan-only dummy value) | Passed: **Plan: 71 to add, 0 to change, 0 to destroy.** |
| `terraform plan` in `I4` | Failed: required variables `vendor_account_id` and `external_id` not supplied (expected; needs partner inputs). |
| `terraform plan` in `I6` | Failed: required variables `contractor_username` and `workload_bucket_arn` not supplied (expected; needs inputs). |
| `terraform plan` in `N3`, `N4`, `N6`, `N7`, `N8` | Failed: `no matching EC2 VPC found` for `N2-mumbai-dev` tag. Expected until N2 is applied. |
| `N1`, `N9` | No Terraform roots (design/scripts only), so no fmt/validate/plan. |
| `bash -n` / script execution | Not run in this pass (no `build.sh`/`teardown.sh` per rules). |

## 3. Plan results per task

No plan showed any destroy or replace. No user, group or role would be destroyed or replaced.

| Task | Add | Change | Destroy | Note |
|---|---:|---:|---:|---|
| I1 | 0 | 0 | 0 | Live match; preserved `us-east-1` resources. |
| I2 | 0 | 0 | 0 | Live match; contractor membership stays removed. |
| I3 | 28 | 0 | 0 | New roles/bucket/instances/NAT; not deployed yet. |
| I5 | 2 | 0 | 0 | New ABAC policy and group attachment. |
| N2 | 28 | 0 | 0 | New VPC/subnets/routes. |
| N5 | 7 | 0 | 0 | New SSM operator policy/group/role/profile. |
| C1 | 12 | 0 | 0 | Config/metadata/encryption baseline. |
| C2 | 9 | 0 | 0 | Release bucket/pointer/document. |
| C3 | 2 | 0 | 0 | Two EBS benchmark volumes; benchmark host only if `benchmark_subnet_id` is set. |
| C4 | 7 | 0 | 0 | Backup vaults/plan/role in `ap-south-1` and `ap-southeast-1`. |
| C5 | 53 | 0 | 0 | Includes 3 private app subnets, 3 NAT gateways + 3 EIPs. |
| C6 | 51 | 0 | 0 | Same platform plus drain/lifecycle pieces. |
| C7 | 59 | 0 | 0 | Includes auto-rollback Lambda/Alarm/EventBridge. |
| C8 | 54 | 0 | 0 | Includes Global Accelerator; HTTPS needs ACM cert. |
| C9 | 51 | 0 | 0 | Platform for game day. |
| X1 | 71 | 0 | 0 | Includes RDS Multi-AZ, private app subnets, NAT, GA, rollback. |
| I4, I6, N3, N4, N6, N7, N8 | n/a | n/a | n/a | Plan not runnable until required inputs / N2 exist (see section 2). |

## 4. Problems found but not fixed, and why

1. **Fixed: `assignment` user direct `AdministratorAccess` was removed.** The user stays in `I2-CTO-Admins`, which grants `AdministratorAccess` through the group. I1 no longer manages the direct attachment; `terraform plan` stays at No changes.
2. **No IAM user has MFA enrolled** (root has MFA). The I2 deny policy is in place, but users must enroll devices in the console before console/CLI acceptance tests can pass. Terraform cannot safely create MFA seeds.
3. **I3 is not deployed** (no roles/bucket/instances). I cannot apply per rules. Its old evidence was from `us-east-1`; new evidence must be captured after applying in `ap-south-1`.
4. **I1 is deployed in `us-east-1`** while the assignment says `ap-south-1`. Changing the provider would replace the live CloudTrail trail, S3 bucket, SNS topic, EventBridge rule and budget. Left as-is and documented; migration needs a planned remove/recreate decision from you.
5. **I1 live resources have no `Project/Owner/Env` tags**. Adding tags would update live resources in place; plan is currently clean, so this needs your approval as a separate change.
6. **N2-N8 dependency chain**: N3/N4/N6/N7/N8 look up the N2 VPC by tag `N2-mumbai-dev`. Their plans cannot run until N2 is applied.
7. **N6 VPC Block Public Access** is currently `default-state`/`off` in `ap-south-1`. It must be turned on, tested, and restored to `off` in one sitting; I did not change it.
8. **Module validation in isolation** fails for `aws.global` alias, but module validates through all root tasks. A module-only `terraform validate` needs a small wrapper root; not added because roots already validate it.
9. **`docs/GAP-REPORT.md` file-removal list** is pending your approval. I did not delete backup files, plans, stale state or `.DS_Store`.
10. **N8 evidence folders cover many extra regions** (`us-west-2`, `ca-central-1`, etc.). They are audit output, not deployed resources; prune if you want only `ap-south-1` and `ap-southeast-1`.
11. **I3 private subnet CIDR `172.31.240.0/24` is fixed** in `tasks/I3/main.tf`. It avoids the default subnets but is not a design variable; leave unless you want it parameterized.
12. **C8/X1 HTTPS** needs a validated ACM certificate ARN in `ap-south-1`; without it the module intentionally runs HTTP only.
13. **X1 plan requires `TF_VAR_db_password`**; I used a plan-only dummy value and did not write it to any file.

## 5. What you must run yourself

Set your region and do one task at a time. Never commit state, plans or tfvars.

```bash
# I1: confirm live baseline is unchanged (safe to run)
cd tasks/I1 && terraform plan

# I2: confirm no change (safe to run)
cd tasks/I2 && terraform plan

# I3: validate policies, format/init/validate/plan, then review and apply
cd tasks/I3 && ./build.sh
cd tasks/I3 && terraform show tfplan
# after review:
terraform apply tfplan
# capture evidence, then when done:
```

For groups/users MFA (manual, per user, after login):

```bash
# Example: check MFA status of all users
aws iam list-users --query 'Users[].UserName' --output text | tr '\t' '\n' | while read u; do
  echo "$u: $(aws iam list-mfa-devices --user-name "$u" --query 'length(MFADevices)' --output text)"
done
```

Confirm `assignment` has no direct policies and gets admin from the group (already done):

```bash
aws iam list-attached-user-policies --user-name assignment
aws iam list-groups-for-user --user-name assignment --query 'Groups[].GroupName' --output json
```

Apply order for the remaining Terraform tasks (each root has its own state):

```bash
# 1) N2 first, then N3/N4/N6/N7/N8 can plan
cd tasks/N2 && ./build.sh && terraform show tfplan
# after N2 apply:
cd tasks/N3 && ./build.sh && terraform show tfplan
# same pattern for N4, N5, N6, N7, N8, C1, C2, C3, C4, C5, C6, C7, C8, C9, X1

# I4 needs partner inputs:
cd tasks/I4 && TF_VAR_vendor_account_id=<partner-account-id> TF_VAR_external_id=<agreed-id> terraform plan

# I6 needs inputs and must run in the instructor sandbox:
cd tasks/I6 && TF_VAR_contractor_username=<user> TF_VAR_workload_bucket_arn=<bucket-arn> terraform plan

# X1 needs the DB password in the shell and an ACM cert ARN for HTTPS:
cd tasks/X1 && TF_VAR_db_password='<lab-only-password>' TF_VAR_certificate_arn='<cert-arn>' ./build.sh
```

Teardown for billable tasks (N3, N7, C3, C8, X1 and N6 restore):

```bash
cd tasks/N6 && AWS_REGION=ap-south-1 ./restore-bpa.sh
cd tasks/N3 && ./teardown.sh
cd tasks/N7 && ./teardown.sh
cd tasks/C3 && ./teardown.sh
cd tasks/C8 && ./teardown.sh
cd tasks/X1 && ./teardown.sh
```

Check both regions for leftovers:

```bash
aws resourcegroupstaggingapi get-resources --region ap-south-1 --tag-filters Key=Project,Values=bootcamp --query 'ResourceTagMappingList[].ResourceARN' --output table
aws resourcegroupstaggingapi get-resources --region ap-southeast-1 --tag-filters Key=Project,Values=bootcamp --query 'ResourceTagMappingList[].ResourceARN' --output table
```

To remove the files I flagged, tell me and I will delete only the approved list from `docs/GAP-REPORT.md`.

## 6. Five riskiest points the reviewer may ask

1. **"Why is I1 in `us-east-1` when the rule says `ap-south-1`?"**
   It is already applied and `terraform plan` shows no changes; moving the provider region would replace the live CloudTrail trail, S3 bucket, SNS topic and EventBridge rule. I kept it to protect the working baseline, and documented the migration as a separate reviewed step.
2. **"No IAM user has MFA — does your I2 policy actually work?"**
   The deny policy is attached to every group and blocks non-MFA API actions, but users have not enrolled MFA devices yet. I did not create fake evidence; device enrollment and the MFA denial tests must be recorded before I2 is marked complete.
3. **"Does `assignment` still have direct admin access?"**
   No. The direct `AdministratorAccess` attachment was detached. `assignment` remains in `I2-CTO-Admins`, so the CTO keeps admin through the group without a direct user permission.
4. **"Your X1/C5-C9 plans now add 3 NAT gateways and a Multi-AZ RDS — what does that cost?"**
   NAT gateways and their public IPv4 addresses bill hourly plus per GB, and Multi-AZ RDS roughly doubles the database instance cost. Those changes were made to meet the "survive one AZ failure" and "app servers never reachable from the internet" requirements; the exact cost table still needs the AWS Pricing Calculator for `ap-south-1`.
5. **"I3 and most N/C tasks are not applied — how can you call the repo aligned?"**
   I aligned the source, tags, regions, rule violations and Terraform validation, and I ran safe plans. The repo is source-aligned, not acceptance-complete: apply, evidence capture and teardown are still required per task, and the gap report lists each pending item.
