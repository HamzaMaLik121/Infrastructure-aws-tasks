# N6 — A guarantee against public exposure

**Level:** Advanced · region-wide account control

## Scenario
Use VPC Block Public Access ingress-only mode with explicit public-tier exclusions while retaining NAT egress.

## Acceptance criteria
- [ ] Public-IP test instance outside public tier is unreachable.
- [ ] Approved ALB remains reachable.
- [ ] App NAT egress works.
- [ ] Before/after path matrix tested.
- [ ] Original setting restored and developers cannot disable it.

## Required deliverables
Design record, diagram, build/teardown scripts, and repeatable evidence for every criterion.

## Execution safety
Build scripts run init/fmt/validate/plan only. Review the plan and apply manually. The lab uses ap-south-1, as the PDF requires.
