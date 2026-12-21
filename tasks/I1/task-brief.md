# I1 — Secure the account before anyone joins

**Level:** Core  
**Status:** See `../../ASSIGNMENT-STATUS.md`; folder presence is not completion.

## Problem
Establish the root-account security baseline before other people or workloads are added.

## Acceptance criteria from the assignment
- [ ] Root has MFA and no access keys, shown from two independent sources.
- [ ] Daily administration happens through a named, non-root identity.
- [ ] A root sign-in creates a notification someone actually receives.
- [ ] Every resource shared outside the account is listed and removed or justified.
- [ ] A monthly budget alert goes to the finance manager.

## Required deliverables
- `design.md`: one-page design record with at least two genuine options, chosen option and trade-offs.
- `diagram.mmd`: as-built diagram with resource names, CIDRs and AZs where applicable.
- `build.sh` and `teardown.sh`: repeatable create/delete scripts; no hard-coded resource IDs.
- `evidence/`: commands, trimmed output and one sentence proving each acceptance criterion.

## Safety and implementation notes
- This folder may initially be scaffold-only. Do not run `build.sh` until the task's Terraform/configuration is implemented and `.implementation-ready` is deliberately created after review.
- For billable tasks, build, prove and tear down in the same sitting.
- Current lab region is `us-east-1`, which deviates from the PDF's `ap-south-1` rule. Record this in the design.
