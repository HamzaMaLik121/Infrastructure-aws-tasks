# C1 — Launch standards for every instance

**Level:** Core  
**Status:** See `../../ASSIGNMENT-STATUS.md`; folder presence is not completion.

## Problem
Set secure regional EC2 defaults for IMDSv2, encrypted EBS and ownership tags.

## Acceptance criteria from the assignment
- [ ] A launch requesting insecure metadata settings fails and the error is shown.
- [ ] A new instance rejects a metadata request without a token.
- [ ] A new EBS volume is encrypted by default.
- [ ] Untagged launches are prevented or detected within a day; the choice is justified.

## Required deliverables
- `design.md`: one-page design record with at least two genuine options, chosen option and trade-offs.
- `diagram.mmd`: as-built diagram with resource names, CIDRs and AZs where applicable.
- `build.sh` and `teardown.sh`: repeatable create/delete scripts; no hard-coded resource IDs.
- `evidence/`: commands, trimmed output and one sentence proving each acceptance criterion.

## Safety and implementation notes
- Implementation is now present in this folder. `build.sh` is plan-only; it never applies. Review all billable resources and acceptance evidence before manual apply.
- For billable tasks, build, prove and tear down in the same sitting.
- Current lab region is `ap-south-1`, as the PDF requires.
