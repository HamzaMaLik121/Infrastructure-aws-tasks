# C2 — How software reaches an instance

**Level:** Core  
**Status:** See `../../ASSIGNMENT-STATUS.md`; folder presence is not completion.

## Problem
Separate application delivery from instance boot and make releases repeatable and reversible.

## Acceptance criteria from the assignment
- [ ] Boot-to-healthy time is measured before and after.
- [ ] Release v2 and rollback to v1 each require one change in one place.
- [ ] A command/report maps every running instance to its release.
- [ ] The design compares audit trail with at least one alternative.

## Required deliverables
- `design.md`: one-page design record with at least two genuine options, chosen option and trade-offs.
- `diagram.mmd`: as-built diagram with resource names, CIDRs and AZs where applicable.
- `build.sh` and `teardown.sh`: repeatable create/delete scripts; no hard-coded resource IDs.
- `evidence/`: commands, trimmed output and one sentence proving each acceptance criterion.

## Safety and implementation notes
- Implementation is now present in this folder. `build.sh` is plan-only; it never applies. Review all billable resources and acceptance evidence before manual apply.
- For billable tasks, build, prove and tear down in the same sitting.
- Current lab region is `ap-south-1`, as the PDF requires.
