# N4 — Filtering traffic between tiers

**Level:** Core

## Scenario
Enforce internet-to-ALB 80/443, ALB-to-app 8080, app-to-DB 5432, approved admin path, and block 203.0.113.0/24.

## Acceptance criteria
- [ ] Reachability matrix tests allowed and denied flows.
- [ ] Attacking range blocked after substituting tester IP.
- [ ] Broken rule detected in Flow Logs.
- [ ] Explain stateful SG vs stateless NACL.

## Required deliverables
Design record, diagram, build/teardown scripts, and repeatable evidence for every criterion.

## Execution safety
Build scripts run init/fmt/validate/plan only. Review the plan and apply manually. The lab uses ap-south-1, as the PDF requires.
