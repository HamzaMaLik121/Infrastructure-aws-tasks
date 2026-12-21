# N3 — Design record: Internet egress for private servers

## Problem
Provide resilient outbound access for app subnets while DB remains isolated; compare three egress designs.

## Options considered
| Option | Description | Benefits | Trade-offs |
|---|---|---|---|
| Regional NAT | One NAT Gateway auto-expands across AZs. | Less per-AZ management. | Hourly and processing charges; AZ expansion may take up to 60 minutes. |
| Zonal NAT per AZ | One NAT per AZ. | AZ-local path and predictable per-AZ IPs. | Three NAT hourly charges. |
| Single zonal NAT | One NAT for all app AZs. | Lower baseline hourly cost. | Single AZ failure dependency. |

## Chosen design
Use Regional NAT Gateway, AWS provider >=6.24, route app route tables through it; keep DB route tables local-only.

## What I give up
Regional NAT still bills per active AZ/hour and per GB; use manual EIP mapping if exact fixed allowlist IPs are required.

## Validation
For each acceptance criterion, save the exact command, trimmed output, and one sentence explaining what it proves. A plan is not deployment evidence.

## Region and tags
ap-south-1 is the PDF region; new resources use Project=bootcamp, Owner=Hamza, Env=lab.

## Monthly cost basis
See `evidence/cost-comparison.csv` and `evidence/cost-assumptions.md`. The 100 GB/month traffic volume is an explicit estimate because the assignment does not supply Rahbar's traffic volume. Recalculate with Cost Explorer or Pricing Calculator before review. Regional NAT is charged per active AZ-hour, not merely one resource-hour.

## AZ failure and expansion behavior
The Regional NAT is provisioned in manual mode with one EIP associated to each of the three active AZs. If one AZ fails, the other AZ configurations remain available; workloads in the failed AZ are themselves unavailable. Manual mode does not auto-expand into a newly used AZ: allocate an EIP and add the new AZ block through a reviewed Terraform change before scheduling workloads there. AWS's automatic mode expands on ENI detection and can take up to 60 minutes, so do not assume a newly launched workload has immediate same-AZ NAT affinity.
