# N2 — The VPC layout

**Level:** Core

## Scenario
Build Mumbai dev VPC with public load-balancer, private app and isolated database subnets across three AZs.

## Acceptance criteria
- [ ] CLI subnet and route table output matches diagram.
- [ ] Every route is justified.
- [ ] App and DB subnets do not auto-assign public IPs.
- [ ] DB route tables have no default route.

## Required deliverables
Design record, diagram, build/teardown scripts, and repeatable evidence for every criterion.

## Execution safety
Build scripts run init/fmt/validate/plan only. Review the plan and apply manually. The lab uses ap-south-1, as the PDF requires.
