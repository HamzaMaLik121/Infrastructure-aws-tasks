# N7 — Connecting partner and shared-services VPCs

**Level:** Advanced · costs money · partner required

## Scenario
Connect dev, prod, shared-services and partner VPCs with only the intended routes.

## Acceptance criteria
- [ ] Connectivity matrix for all four VPCs.
- [ ] Partner reaches tasks-api only.
- [ ] Dev and prod reach shared services but not each other.
- [ ] Private names resolve in required VPCs.
- [ ] Hourly resources torn down same day.

## Required deliverables
Design record, diagram, build/teardown scripts, and repeatable evidence for every criterion.

## Execution safety
Build scripts run init/fmt/validate/plan only. Review the plan and apply manually. The lab uses ap-south-1, as the PDF requires.

## Integration notes
This Terraform root assumes the partner VPC is in the same AWS account and region. A cross-account partner requires a Route 53 VPC association authorization in the hosted-zone owner account and an association in the partner account. The tasks-api ingress rule is additive: inspect and remove any existing broad ingress rules from the supplied security group before claiming partner-only access.

The partner TGW route table must contain only the dedicated tasks-api service-subnet CIDRs, not the entire dev VPC CIDR. The tasks-api targets must be placed in those dedicated subnets; the security group then narrows access to the verified listener port.
