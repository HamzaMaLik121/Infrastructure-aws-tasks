# N2 — Design record: The VPC layout

## Problem
Build Mumbai dev VPC with public load-balancer, private app and isolated database subnets across three AZs.

## Options considered
| Option | Description | Benefits | Trade-offs |
|---|---|---|---|
| Three-tier multi-AZ VPC | 3 public /24, 3 app /20, 3 DB /24. | Resilience and isolation. | More routes/subnets. |
| Single public subnet | All resources share subnet. | Simple. | Fails isolation and AZ requirements. |

## Chosen design
VPC 10.0.0.0/16; only public tier routes to IGW. App and DB have local-only routes until N3.

## What I give up
App egress is intentionally deferred to N3.

## Validation
For each acceptance criterion, save the exact command, trimmed output, and one sentence explaining what it proves. A plan is not deployment evidence.

## Region and tags
ap-south-1 is the PDF region; new resources use Project=bootcamp, Owner=Hamza, Env=lab.
