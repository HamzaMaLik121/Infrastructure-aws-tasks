# I2 — An access model for the people

**Level:** Core  
**Status:** See `../../ASSIGNMENT-STATUS.md`; folder presence is not completion.

## Problem
Build a role/group-based sign-in and permission model for the CTO, developers, contractor, finance manager and auditors.

## Acceptance criteria from the assignment
- [ ] An access matrix covers at least 12 actions; every cell is tested as allowed or denied.
- [ ] A user with only long-term access keys and no MFA session is denied.
- [ ] An auditor can list buckets and read configuration but cannot download an object.
- [ ] The finance manager can open bills but cannot list instances.
- [ ] A developer cannot stop an instance tagged Env=prod.

## Required deliverables
- `design.md`: one-page design record with at least two genuine options, chosen option and trade-offs.
- `diagram.mmd`: as-built diagram with resource names, CIDRs and AZs where applicable.
- `build.sh` and `teardown.sh`: repeatable create/delete scripts; no hard-coded resource IDs.
- `evidence/`: commands, trimmed output and one sentence proving each acceptance criterion.

## Safety and implementation notes
- This folder may initially be scaffold-only. Do not run `build.sh` until the task's Terraform/configuration is implemented and `.implementation-ready` is deliberately created after review.
- For billable tasks, build, prove and tear down in the same sitting.
- Current lab region is `ap-south-1`, as the PDF requires.
