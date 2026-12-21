# I6 — A delegated admin who cannot escalate

**Level:** Challenge

## Scenario
Delegate workload role creation while enforcing a CTO-approved permissions ceiling.

## Acceptance criteria
- [ ] Contractor creates bounded workload role and instance profile.
- [ ] Role creation without approved boundary is denied.
- [ ] Seven privilege escalation attempts are denied and recorded.
- [ ] A novel teammate escalation attempt fails.

## Required deliverables
Design record, diagram, build/teardown scripts, and repeatable evidence for every criterion.

## Execution safety
Build scripts run init/fmt/validate/plan only. Review the plan and apply manually. The lab uses ap-south-1, as the PDF requires.
