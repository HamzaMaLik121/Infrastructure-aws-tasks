# N5 — Admin access to private servers

**Level:** Core

## Scenario
Provide named shell access to private app servers and laptop-to-PostgreSQL debugging without public admin ports.

## Acceptance criteria
- [ ] Named engineer opens shell to private app EC2.
- [ ] PostgreSQL reached by SSM port forwarding.
- [ ] No admin port open to 0.0.0.0/0.
- [ ] Session log identifies person and time.
- [ ] Removing one permission blocks next session.

## Required deliverables
Design record, diagram, build/teardown scripts, and repeatable evidence for every criterion.

## Execution safety
Build scripts run init/fmt/validate/plan only. Review the plan and apply manually. The lab uses ap-south-1, as the PDF requires.

## Dependencies
The instance profile created here must be attached to the private app EC2 from C1. The app subnet needs N3 NAT egress for the SSM agent. Create/test N3 and N5 in the same cost-controlled sitting, capture evidence, then tear down billable NAT resources.

C1 app instances must be tagged `Project=bootcamp` and `Role=app` for the Session Manager target condition. The instance profile from N5 is attached by the C1 EC2 module.
