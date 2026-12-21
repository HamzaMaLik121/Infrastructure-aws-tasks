# N4 — Design record: Filtering traffic between tiers

## Problem
Enforce internet-to-ALB 80/443, ALB-to-app 8080, app-to-DB 5432, approved admin path, and block 203.0.113.0/24.

## Options considered
| Option | Description | Benefits | Trade-offs |
|---|---|---|---|
| SGs plus NACL deny | SG references for tiers; NACL blocks source range. | Stateful workload policy plus explicit subnet deny. | NACL ephemeral-port rules need care. |
| NACL only | Use stateless subnet filters. | Central subnet scope. | Harder to maintain. |

## Chosen design
Use SG references for ALB→app and app→DB; NACL deny rule blocks abusive range.

## What I give up
NACL return traffic and rule order require careful tests.

## Validation
For each acceptance criterion, save the exact command, trimmed output, and one sentence explaining what it proves. A plan is not deployment evidence.

## Region and tags
ap-south-1 is the PDF region; new resources use Project=bootcamp, Owner=Hamza, Env=lab.
