# I8 — Design record: Access incidents

## Problem
Diagnose six instructor-provided broken IAM permission setups using symptoms and least-privilege fixes.

## Options considered
| Option | Description | Benefits | Trade-offs |
|---|---|---|---|
| Policy simulator and live test | Reproduce exact call; inspect identity, resource, boundary and session policies. | Repeatable diagnosis. | Simulator does not model every authorization context. |
| Attach broad access | Add broad managed policy. | Fast. | Masks cause and violates least privilege. |

## Chosen design
Use policy simulation, exact CLI reproduction and inspection of all authorization layers.

## What I give up
Cross-account resource policies, KMS and service-specific behavior need live tests.

## Validation
For each acceptance criterion, save the exact command, trimmed output, and one sentence explaining what it proves. A plan is not deployment evidence.

## Region and tags
ap-south-1 is the PDF region; new resources use Project=bootcamp, Owner=Hamza, Env=lab.
