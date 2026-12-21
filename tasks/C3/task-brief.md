# C3 — Storage for a self-managed database

**Level:** Advanced · small cost  
**Status:** See `../../ASSIGNMENT-STATUS.md`; folder presence is not completion.

## Problem
Choose an EC2/EBS combination for a PostgreSQL workload with measured IOPS and throughput targets.

## Acceptance criteria from the assignment
- [ ] At least two EBS and two instance types are compared; the binding limit is identified.
- [ ] Standard disk benchmark results are compared with the target.
- [ ] Volume performance is increased while mounted and under load without unmount/reboot.
- [ ] A monthly cost is supplied for each option.
- [ ] Test volumes are deleted.

## Required deliverables
- `design.md`: one-page design record with at least two genuine options, chosen option and trade-offs.
- `diagram.mmd`: as-built diagram with resource names, CIDRs and AZs where applicable.
- `build.sh` and `teardown.sh`: repeatable create/delete scripts; no hard-coded resource IDs.
- `evidence/`: commands, trimmed output and one sentence proving each acceptance criterion.

## Safety and implementation notes
- Implementation is now present in this folder. `build.sh` is plan-only; it never applies. Review all billable resources and acceptance evidence before manual apply.
- For billable tasks, build, prove and tear down in the same sitting.
- Current lab region is `ap-south-1`, as the PDF requires.
