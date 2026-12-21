# I6 — Design record: A delegated admin who cannot escalate

## Problem
Delegate workload role creation while enforcing a CTO-approved permissions ceiling.

## Options considered
| Option | Description | Benefits | Trade-offs |
|---|---|---|---|
| Permissions boundary | Require approved boundary on created roles. | Maximum permissions centrally capped. | Trust and PassRole still need review. |
| Manual approval | CTO creates each role. | Strong central control. | Does not meet self-service requirement. |

## Chosen design
Use a workload-role permissions boundary, constrained role namespace and PassRole service condition.

## What I give up
A boundary is not a substitute for SCPs, trust-policy review or resource-policy controls.

## Validation
For each acceptance criterion, save the exact command, trimmed output, and one sentence explaining what it proves. A plan is not deployment evidence.

## Region and tags
ap-south-1 is the PDF region; new resources use Project=bootcamp, Owner=Hamza, Env=lab.

## Delegation scope
The contractor may manage only roles named `workload-<contractor_username>-*` and matching instance profiles. The boundary's S3 object access is scoped to the approved workload bucket ARN. The contractor must use a disposable instructor-sandbox user; never use the already-offboarded I7 identity.
