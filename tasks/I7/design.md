# I7 — Design record: Offboarding and an access review

## Problem
Review unused identities and permissions, reduce one policy based on usage, and offboard the contractor without breaking workloads.

## Options considered
| Option | Description | Benefits | Trade-offs |
|---|---|---|---|
| Evidence-led offboarding | Inventory, approve, disable, remove grants, verify roles. | Auditable and staged. | Usage reports have limits. |
| Immediate deletion | Delete the user immediately. | Fast. | Loses attribution and can break dependencies. |

## Chosen design
Disable console login and keys, remove group membership and direct grants, retain the IAM identity for audit, and independently verify workload roles.

## What I give up
Service-last-accessed and CloudTrail are not lifetime proofs of non-use.

## Validation
For each acceptance criterion, save the exact command, trimmed output, and one sentence explaining what it proves. A plan is not deployment evidence.

## Region and tags
ap-south-1 is the PDF region; new resources use Project=bootcamp, Owner=Hamza, Env=lab.
