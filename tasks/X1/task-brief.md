# X1 — Go-live design review

**Level:** Capstone · costs money  
**Status:** See `../../ASSIGNMENT-STATUS.md`; folder presence is not completion.

## Problem
Bring identity, network, compute, storage and recovery together into a repeatable clean-region build and defended go-live design.

## Acceptance criteria from the assignment
- [ ] One architecture diagram covers all five areas.
- [ ] A consolidated design document resolves conflicts among task designs.
- [ ] A traceability table maps each business requirement to a decision and automated check.
- [ ] A monthly AWS Pricing Calculator estimate explains the three largest costs.
- [ ] Scripts build, check and tear down everything from an empty region.
- [ ] Every business requirement maps to at least one automated check.
- [ ] A clean build passes every check and the run is recorded.
- [ ] After teardown, no Project=bootcamp resource remains in either required region.
- [ ] The design can be defended in a 20-minute review after a changed requirement.

## Required deliverables
- `design.md`: one-page design record with at least two genuine options, chosen option and trade-offs.
- `diagram.mmd`: as-built diagram with resource names, CIDRs and AZs where applicable.
- `build.sh` and `teardown.sh`: repeatable create/delete scripts; no hard-coded resource IDs.
- `evidence/`: commands, trimmed output and one sentence proving each acceptance criterion.

## Safety and implementation notes
- Implementation is now present in this folder. `build.sh` is plan-only; it never applies. Review all billable resources and acceptance evidence before manual apply.
- For billable tasks, build, prove and tear down in the same sitting.
- Current lab region is `ap-south-1`, as the PDF requires.
