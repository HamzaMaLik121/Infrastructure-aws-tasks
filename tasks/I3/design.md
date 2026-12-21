# I3 — Design record: Identities for the workloads

**Level:** Core
**Status:** Terraform written and validated; not currently deployed in the live account (no I3 roles/bucket found). Apply only after reviewing the plan.

## Problem in my own words

Three workloads on EC2 share one S3 bucket. `notes-api` writes and reads `photos/`. `tasks-api` writes and reads `pod/`. The nightly reconciliation job writes `reports/` and reads `photos/` and `pod/`. No server may store long-lived AWS credentials. Each workload must get temporary credentials and must not read another workload's prefix.

## Requirements and constraints

- Least-privilege S3 access per workload prefix.
- No long-lived credentials on servers or in repositories.
- Every policy checked by an automated validator before deployment.
- No instance credential file; credentials come from an EC2 instance profile and expire.
- Each workload tested allowed and denied across all prefixes and bucket listing.

## Options considered

| Option | How it works | Benefits | Cost / resilience / operational trade-offs |
|---|---|---|---|
| A — Three IAM roles + EC2 instance profiles, S3 prefix policies, IMDSv2 | Each instance gets temporary credentials from IMDSv2; no keys on disk | Meets no-long-lived-credential rule; per-workload isolation; easy to rotate | Requires EC2 instance profile; role permissions must be tested; no cross-account reuse |
| B — IAM user access keys stored on each server | Static key per workload | Quick | Violates the no-long-lived-credentials rule; key leakage risk; rotation burden |
| C — One shared role for all workloads | Single role allows all prefixes | Fewer roles | Any workload can read all prefixes; fails isolation criterion |

## Chosen design

Option A, managed by Terraform in `tasks/I3`:

- One S3 bucket `bootcamp-i3-workloads-<account-id>-<region>` with public access block, AES256 default encryption and versioning.
- Three IAM roles and instance profiles: `I3-notes-api`, `I3-tasks-api`, `I3-nightly-reconciliation`.
- Three identity policies from `policies/*.json`: exact prefix allows and explicit deny on bucket listing (`s3:ListBucket` not granted).
- AmazonSSMManagedInstanceCore attached for administration without SSH.
- EC2 instances run in a private subnet with no public IP, no inbound security-group rules, IMDSv2 required, and outbound through a NAT gateway in the default VPC's public subnet.
- `build.sh` runs AWS IAM Access Analyzer `validate-policy` on every rendered policy and fails on error or security warning, then runs fmt/init/validate/plan only.

## Why this option

Temporary role credentials through the instance profile meet the "no long-lived credentials" and "expiration" criteria. Separate roles per workload enforce prefix isolation. Access Analyzer gives repeatable automated policy validation before deploy.

## What I give up

- A NAT gateway and public IPv4 address bill hourly (about USD 33–37/month if left running); tear down the same sitting and after screenshots.
- The private subnet is in one AZ of the default VPC; production would use the N2 three-AZ VPC.
- SSM is used for admin access instead of SSH; this needs outbound HTTPS through NAT.
- VPC endpoints are out of scope by course rule, so S3/SSM traffic uses NAT.

## Cost

- NAT gateway: about USD 0.045/hour × 730 ≈ USD 32.85/month.
- NAT public IPv4: about USD 0.005/hour × 730 ≈ USD 3.65/month.
- Three t3.micro instances and 3 EBS root volumes: small; within free tier if eligible, otherwise hourly.
- S3 storage/requests: negligible at lab volume.

## Validation and rollback

- `./build.sh` validates the JSON policies with Access Analyzer and runs `terraform fmt` / `init` / `validate` / `plan -out=tfplan`.
- Apply only after plan review; then run `./test-access.sh` for the allowed/denied matrix and save evidence.
- Instance user data writes only role name and credential expiry (no secrets) to `/var/log/i3/credential-expiry.txt`.
- Teardown destroys only this task's state; confirm the I3 S3 bucket is empty or force-destroyed as configured.

## Region and tags

Region `ap-south-1` (PDF default). Resources use `Project=bootcamp`, `Owner=Hamza`, `Env=lab`, `Task=I3` via provider default tags and local tags.
