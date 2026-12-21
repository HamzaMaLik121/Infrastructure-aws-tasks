# I5 — Design record: Team self-service without a policy per person

## Problem
Tracking and Pickups developers manage only their own tagged EC2 instances using one shared policy.

## Options considered
| Option | Description | Benefits | Trade-offs |
|---|---|---|---|
| ABAC | Compare principal Squad tag with resource Squad tag. | One shared policy; scalable. | Tag governance is security critical. |
| Per-squad policies | Two separate policies. | Simple initially. | Policy edits as teams change. |

## Chosen design
Use one ABAC policy and deny developers the ability to alter protected Squad tags.

## What I give up
ABAC depends on trustworthy principal tags and controlled tag administration.

## Validation
For each acceptance criterion, save the exact command, trimmed output, and one sentence explaining what it proves. A plan is not deployment evidence.

## Region and tags
ap-south-1 is the PDF region; new resources use Project=bootcamp, Owner=Hamza, Env=lab.
