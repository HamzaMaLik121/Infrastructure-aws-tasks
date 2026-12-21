# C7 — Releases that roll themselves back

**Level:** Advanced  
**Status:** See `../../ASSIGNMENT-STATUS.md`; folder presence is not completion.

## Problem
Use gradual instance replacement and automatic rollback when application health degrades.

## Acceptance criteria from the assignment
- [ ] A deliberately broken release is detected and automatically undone; status history is saved.
- [ ] A k6 run captures customer-visible error rate during the bad release.
- [ ] A good release completes automatically.
- [ ] Detection and recovery times are measured.
- [ ] The design explains how serving capacity stays at or above 90% and its cost.

## Required deliverables
- `design.md`: one-page design record with at least two genuine options, chosen option and trade-offs.
- `diagram.mmd`: as-built diagram with resource names, CIDRs and AZs where applicable.
- `build.sh` and `teardown.sh`: repeatable create/delete scripts; no hard-coded resource IDs.
- `evidence/`: commands, trimmed output and one sentence proving each acceptance criterion.

## Safety and implementation notes
- Implementation is now present in this folder. `build.sh` is plan-only; it never applies. Review all billable resources and acceptance evidence before manual apply.
- For billable tasks, build, prove and tear down in the same sitting.
- Current lab region is `ap-south-1`, as the PDF requires.
