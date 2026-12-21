# C5 — A scaling strategy for Rahbar's traffic

**Level:** Advanced  
**Status:** See `../../ASSIGNMENT-STATUS.md`; folder presence is not completion.

## Problem
Combine scheduled, predictive/target tracking or other scaling for a daily curve, 5× rush and restartable nightly job.

## Acceptance criteria from the assignment
- [ ] A k6 5× rush test reports p95 latency and error rate against targets.
- [ ] A capacity-versus-load graph labels why each scaling action occurred.
- [ ] Campaign capacity is ready before the announced start.
- [ ] The nightly job survives simulated capacity loss and finishes.
- [ ] Day and night costs are estimated.

## Required deliverables
- `design.md`: one-page design record with at least two genuine options, chosen option and trade-offs.
- `diagram.mmd`: as-built diagram with resource names, CIDRs and AZs where applicable.
- `build.sh` and `teardown.sh`: repeatable create/delete scripts; no hard-coded resource IDs.
- `evidence/`: commands, trimmed output and one sentence proving each acceptance criterion.

## Safety and implementation notes
- Implementation is now present in this folder. `build.sh` is plan-only; it never applies. Review all billable resources and acceptance evidence before manual apply.
- For billable tasks, build, prove and tear down in the same sitting.
- Current lab region is `ap-south-1`, as the PDF requires.
