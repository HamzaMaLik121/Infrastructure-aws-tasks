# I7 — Offboarding and an access review

**Level:** Core

## Scenario
Review unused identities and permissions, reduce one policy based on usage, and offboard the contractor without breaking workloads.

## Acceptance criteria
- [ ] Findings list includes last-used evidence.
- [ ] One policy is reduced with before/after diff.
- [ ] Contractor cannot sign in or use keys.
- [ ] Contractor-created workload roles still work.
- [ ] Reusable checklist is complete.

## Required deliverables
Design record, diagram, build/teardown scripts, and repeatable evidence for every criterion.

## Execution safety
The build script runs a read-only IAM review and writes evidence. The offboarding and policy-shrink scripts are separate, confirmation-gated operations. This task has no Terraform root.
