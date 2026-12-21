# N3 — Internet egress for private servers

**Level:** Advanced · costs money

## Scenario
Provide resilient outbound access for app subnets while DB remains isolated; compare three egress designs.

## Acceptance criteria
- [ ] All app subnets reach internet; DB does not.
- [ ] Egress IPs stable for instance replacement.
- [ ] AZ-loss behavior demonstrated or shown by configuration.
- [ ] Three-design monthly cost table; no unattached EIPs after teardown.

## Required deliverables
Design record, diagram, build/teardown scripts, and repeatable evidence for every criterion.

## Execution safety
Build scripts run init/fmt/validate/plan only. Review the plan and apply manually. The lab uses ap-south-1, as the PDF requires.
