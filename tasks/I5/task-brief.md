# I5 — Team self-service without a policy per person

**Level:** Advanced

## Scenario
Tracking and Pickups developers manage only their own tagged EC2 instances using one shared policy.

## Acceptance criteria
- [ ] Each squad can manage its own instances.
- [ ] Each squad is denied actions on the other squad.
- [ ] A fifth developer joins without policy edits.
- [ ] Two tag takeover attempts fail.

## Required deliverables
Design record, diagram, build/teardown scripts, and repeatable evidence for every criterion.

## Execution safety
Build scripts run init/fmt/validate/plan only. Review the plan and apply manually. The lab uses ap-south-1, as the PDF requires.
