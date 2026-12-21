# N6 — Design record: A guarantee against public exposure

## Problem
Prevent internet-initiated traffic from reaching VPC resources through internet gateways, even when routes and security groups permit it. Preserve approved public load-balancer access and outbound NAT connectivity.

## Options considered

| Option | Benefits | Trade-offs |
|---|---|---|
| Regional VPC Block Public Access (block-ingress) with subnet exclusions | Central regional guardrail; does not rely only on individual security groups. | Affects every VPC in the region; requires careful exclusion planning and instructor approval. |
| Per-VPC security groups and network ACLs | Fine-grained control and no regional setting change. | Configuration drift is possible; does not provide the requested account-level guarantee. |

## Chosen design
1. Capture the original regional BPA configuration and existing exclusions.
2. Identify the public load-balancer subnets and create approved BPA exclusions.
3. Verify exclusions are active before enabling block-ingress.
4. Test the deliberately exposed fixture, public ALB and private app NAT egress.
5. Restore the exact original regional setting and remove only exclusions created by this task.

## Scope and safety
BPA is regional and can affect every VPC using an internet gateway in the selected region. Run only in an instructor-approved window. Never assume the original setting was disabled; restore the captured value.

## Test fixture
The temporary N6 instance has a public IPv4 address, an internet-gateway route and an intentionally open TCP/8080 security-group rule. It is placed outside the public load-balancer tier to prove the regional control. Its subnet CIDR is 10.0.3.0/24.

## Developer guardrail
The N6 IAM policy explicitly denies developers the BPA option and exclusion modification actions. Test the effective permissions of a developer principal, not merely the policy document.

## Cost and operations
BPA is an account-level regional control, not a replacement for network design. The temporary EC2 test fixture, public IPv4 address, and any running test resources can incur charges. Remove the fixture after evidence collection.

## Validation and evidence
Record actual before/after results for every path in evidence/bpa-path-matrix.csv. Do not mark a path passed based only on an expected result, Terraform plan, or design diagram.

## Region and tags
This implementation uses ap-south-1 as the PDF requires. New resources use Project=bootcamp, Owner=Hamza, Env=lab.
