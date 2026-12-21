# I2 — Design record: An access model for the people

**Level:** Core
**Status:** Applied in the lab and matched to the live IAM setup.

## Problem in my own words

Rahbar has six kinds of people: CTO, four developers, one DevOps contractor, one finance manager and two auditors. Each must sign in and get only the access their role needs. No permission may be attached directly to a person. MFA is required. Auditors see configuration but no customer data. Finance sees bills only. Developers change dev/staging but read production only. Daily admin work uses a named non-root user.

## Requirements and constraints

- No permission attached directly to an individual.
- MFA required for console and CLI actions.
- Auditors: configuration read, no customer data.
- Finance: billing and budgets only.
- Developers: change dev/staging, read-only production.
- Daily admin is a named non-root identity.
- One shared policy per group; groups scale to 100 staff.

## Options considered

| Option | How it works | Benefits | Cost / resilience / operational trade-offs |
|---|---|---|---|
| A — Five IAM groups with managed and custom policies, users as members | Permissions live on groups only; MFA deny policy attached to every group | Matches all constraints; easy to audit; works in this account | IAM users do not scale to many accounts; MFA enrollment is manual; group membership changes are simple |
| B — Permissions attached per user | Each user gets policies directly | Simple to start | Violates the "no direct permission" rule and grows unmanageable at 100 staff |
| C — IAM Identity Center + permission sets | Directory/IdP SSO, groups mapped to permission sets | Best at 100 staff and many accounts | Needs AWS Organizations / paid plan; course says run that in the instructor sandbox |

## Chosen design

Option A, managed by Terraform in `tasks/I2` and matched to the live groups:

| Group | Policies attached | Members (live) |
|---|---|---|
| `I2-CTO-Admins` | `AdministratorAccess`, `I2-Require-MFA-For-API-Access` | `assignment` |
| `I2-Developers` | `I2-Require-MFA-For-API-Access`, `I2-Developer-Dev-Staging-Only`, `I2-Developer-Configuration-Read` | `developer-01` .. `developer-04` |
| `I2-DevOps-Contractor` | `I2-Require-MFA-For-API-Access`, `I2-Contractor-Configuration-Read` | none (contractor offboarded by I7) |
| `I2-Finance` | `Billing`, `I2-Require-MFA-For-API-Access`, `I2-Finance-Budgets-Only` | `finance-manager` |
| `I2-Auditors` | `SecurityAudit`, `I2-Require-MFA-For-API-Access`, `I2-Auditor-No-Customer-Data` | `auditor-01`, `auditor-02` |

Custom policy behaviour:

- `I2-Require-MFA-For-API-Access`: denies ordinary API actions when `aws:MultiFactorAuthPresent` is false. It exempts MFA enrolment actions and `sts:GetSessionToken` so a user can obtain an MFA session.
- `I2-Developer-Dev-Staging-Only`: allows EC2 change actions only when the resource tag `Env` is `dev` or `staging`; explicitly denies those actions when `Env=prod`; allows read-only inventory actions.
- `I2-Developer-Configuration-Read`: inventory/configuration reads, no S3 object access.
- `I2-Contractor-Configuration-Read`: read-only inventory while a write scope is approved (lab scope only).
- `I2-Auditor-No-Customer-Data`: explicit deny for S3 object reads, DynamoDB item reads, Secrets Manager/SSM values, RDS Data API, and log events.
- `I2-Finance-Budgets-Only`: billing, Cost Explorer, Budgets and invoice reads only.

Users are tagged `Project=bootcamp`, `Owner=Hamza`, `Env=lab`, `Task=I2`. Terraform does not create passwords or access keys. MFA devices are enrolled by each user.

## Why this option

Groups satisfy "no direct permission", one policy change applies to a whole team, and the tag-based developer policy lets dev/staging changes while protecting `Env=prod` without a policy per person. At 100 staff the same groups can be mapped to IAM Identity Center permission sets later.

## What I give up

- IAM users are account-local and need separate lifecycle work per account; Identity Center is better once Organizations is available.
- Auditors get broad `SecurityAudit` plus explicit data denies; a service not listed in the deny could still expose data, so the account must be tested.
- The contractor is read-only here until an approved scoped write policy is written.
- MFA enrolment and password setup are manual, by design (no secret material in Terraform).

## Cost

IAM users, groups, policies and the MFA deny policy are free.

## Validation and rollback

- `terraform plan` in `tasks/I2` must show no destroy and no re-add of the offboarded contractor; `contractor_active` defaults to `false`.
- `evidence/access-matrix.md` records person × action tests (at least 12 actions, allowed and denied).
- Removing the contractor membership is owned by I7 offboarding; I2 must not re-add it.
- Teardown requires typing `DESTROY-I2` and must not delete the existing `assignment` user.

## Region and tags

IAM is global. The provider region is `ap-south-1` (PDF default). Resources use `Project=bootcamp`, `Owner=Hamza`, `Env=lab`.
