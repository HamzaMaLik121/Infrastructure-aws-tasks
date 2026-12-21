# C8 — The load balancing layer

**Level:** Advanced · costs money  
**Status:** See `../../ASSIGNMENT-STATUS.md`; folder presence is not completion.

## Problem
Build HTTPS-only ingress, legacy path compatibility, stable client allowlist addresses, real-IP logging, canary traffic and connection draining.

## Acceptance criteria from the assignment
- [ ] HTTP redirects to HTTPS and TLS 1.1 is refused.
- [ ] An old /api/v1/ path returns the same response as the new path.
- [ ] Customer allowlist addresses remain unchanged when app instances are replaced.
- [ ] App logs show the real client IP.
- [ ] Roughly 10% of 200 new clients reach the new version.
- [ ] Monthly cost is documented.

## Required deliverables
- `design.md`: one-page design record with at least two genuine options, chosen option and trade-offs.
- `diagram.mmd`: as-built diagram with resource names, CIDRs and AZs where applicable.
- `build.sh` and `teardown.sh`: repeatable create/delete scripts; no hard-coded resource IDs.
- `evidence/`: commands, trimmed output and one sentence proving each acceptance criterion.

## Safety and implementation notes
- Implementation is now present in this folder. `build.sh` is plan-only; it never applies. Review all billable resources and acceptance evidence before manual apply.
- For billable tasks, build, prove and tear down in the same sitting.
- Current lab region is `ap-south-1`, as the PDF requires.
