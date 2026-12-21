# N1 — An address plan for the next five years

**Level:** Core · no cost

## Scenario
Reserve non-overlapping CIDRs for dev, staging, prod and shared services in Mumbai and Singapore, office and partner networks.

## Acceptance criteria
- [ ] All planned VPCs and external networks are listed with no overlap.
- [ ] One VPC has 3 AZs × 3 tiers with AWS-reserved addresses deducted.
- [ ] Script checks every pair for overlap.
- [ ] Growth strategy avoids renumbering.

## Required deliverables
Design record, diagram, build/teardown scripts, and repeatable evidence for every criterion.

## Execution safety
This is a pure IPAM design/check task. The build script runs the Python CIDR overlap checker and prints the subnet plan; no AWS provider or Terraform root is required.
