# I3 — Identities for the workloads

**Level:** Core  
**Status:** See `../../ASSIGNMENT-STATUS.md`; folder presence is not completion.

## Problem
Give the notes API, tasks API and nightly reconciliation job only their row-specific S3 prefix permissions.

## Acceptance criteria from the assignment
- [ ] No instance has a credentials file; each uses temporary credentials, with source and expiration shown.
- [ ] Each workload has an allowed/denied test matrix for photos/, pod/, reports/ and bucket listing.
- [ ] An automated validator reports no errors or security warnings for each policy.
- [ ] Credentials for one workload cannot read another workload's prefix.

## Required deliverables
- `design.md`: one-page design record with at least two genuine options, chosen option and trade-offs.
- `diagram.mmd`: as-built diagram with resource names, CIDRs and AZs where applicable.
- `build.sh` and `teardown.sh`: repeatable create/delete scripts; no hard-coded resource IDs.
- `evidence/`: commands, trimmed output and one sentence proving each acceptance criterion.

## Safety and implementation notes
- This folder may initially be scaffold-only. Do not run `build.sh` until the task's Terraform/configuration is implemented and `.implementation-ready` is deliberately created after review.
- For billable tasks, build, prove and tear down in the same sitting.
- Current lab region is `ap-south-1`, as the PDF requires.
