# C9 — AZ failure game day

**Level:** Challenge  
**Status:** See `../../ASSIGNMENT-STATUS.md`; folder presence is not completion.

## Problem
Prepare to move traffic and capacity away from an impaired AZ within ten minutes, then return safely after recovery.

## Acceptance criteria from the assignment
- [ ] A pre-written runbook includes its commands/automation.
- [ ] A timeline records announcement, first action, traffic move, capacity rebuild, recovery and return.
- [ ] k6 error rates are recorded for each phase.
- [ ] Capacity is balanced across AZs at the end.
- [ ] The record identifies next automation and its cost.

## Required deliverables
- `design.md`: one-page design record with at least two genuine options, chosen option and trade-offs.
- `diagram.mmd`: as-built diagram with resource names, CIDRs and AZs where applicable.
- `build.sh` and `teardown.sh`: repeatable create/delete scripts; no hard-coded resource IDs.
- `evidence/`: commands, trimmed output and one sentence proving each acceptance criterion.

## Safety and implementation notes
- Implementation is now present in this folder. `build.sh` is plan-only; it never applies. Review all billable resources and acceptance evidence before manual apply.
- For billable tasks, build, prove and tear down in the same sitting.
- Current lab region is `ap-south-1`, as the PDF requires.
