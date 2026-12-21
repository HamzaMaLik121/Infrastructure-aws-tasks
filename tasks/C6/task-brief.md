# C6 — Graceful launch and termination

**Level:** Advanced  
**Status:** See `../../ASSIGNMENT-STATUS.md`; folder presence is not completion.

## Problem
Prevent traffic before health checks, drain in-flight requests and ship instance logs before termination.

## Acceptance criteria from the assignment
- [ ] A k6 run containing scale-out and scale-in records zero errors.
- [ ] Logs from a terminated instance are present in S3.
- [ ] A 20-second in-flight request completes during scale-in.
- [ ] Scale-out-to-serving time is measured before and after.
- [ ] The cost of faster scale-out is documented.

## Required deliverables
- `design.md`: one-page design record with at least two genuine options, chosen option and trade-offs.
- `diagram.mmd`: as-built diagram with resource names, CIDRs and AZs where applicable.
- `build.sh` and `teardown.sh`: repeatable create/delete scripts; no hard-coded resource IDs.
- `evidence/`: commands, trimmed output and one sentence proving each acceptance criterion.

## Safety and implementation notes
- Implementation is now present in this folder. `build.sh` is plan-only; it never applies. Review all billable resources and acceptance evidence before manual apply.
- For billable tasks, build, prove and tear down in the same sitting.
- Current lab region is `ap-south-1`, as the PDF requires.
