# C4 — Backups and recovery for volumes

**Level:** Core  
**Status:** See `../../ASSIGNMENT-STATUS.md`; folder presence is not completion.

## Problem
Schedule volume backups with seven daily and four weekly points, cross-region copy and deletion recovery.

## Acceptance criteria from the assignment
- [ ] Backups are created automatically on schedule.
- [ ] A different-AZ restore returns a file written before backup.
- [ ] An ap-southeast-1 restore returns the same file.
- [ ] A deleted backup is recovered.
- [ ] Measured restore time is compared with the four-hour target.
- [ ] Monthly retention storage cost is documented.

## Required deliverables
- `design.md`: one-page design record with at least two genuine options, chosen option and trade-offs.
- `diagram.mmd`: as-built diagram with resource names, CIDRs and AZs where applicable.
- `build.sh` and `teardown.sh`: repeatable create/delete scripts; no hard-coded resource IDs.
- `evidence/`: commands, trimmed output and one sentence proving each acceptance criterion.

## Safety and implementation notes
- Implementation is now present in this folder. `build.sh` is plan-only; it never applies. Review all billable resources and acceptance evidence before manual apply.
- For billable tasks, build, prove and tear down in the same sitting.
- Current lab region is `ap-south-1`, as the PDF requires. The disaster-recovery copy destination is `ap-southeast-1`.
