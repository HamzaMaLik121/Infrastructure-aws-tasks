# I4 — Access for the monitoring vendor

**Level:** Advanced · partner required

## Scenario
A SaaS monitoring vendor in its own AWS account needs inventory and metrics access without IAM users or long-lived keys.

## Acceptance criteria
- [ ] Partner assumes role with agreed external ID.
- [ ] AssumeRole without the external ID is denied.
- [ ] Role reads EC2 inventory and CloudWatch metrics but no S3 objects.
- [ ] CloudTrail identifies the partner account.
- [ ] Revoking trust blocks the next request.

## Required deliverables
Design record, diagram, build/teardown scripts, and repeatable evidence for every criterion.

## Execution safety
Build scripts run init/fmt/validate/plan only. Review the plan and apply manually. The lab uses ap-south-1, as the PDF requires.
