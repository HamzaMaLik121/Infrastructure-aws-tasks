# Screenshot register

Capture the AWS Console/CLI proof only after the corresponding task is actually applied and tested. Do not use a Terraform plan as deployment proof.

| Task | Screenshot/evidence target | Status |
|---|---|---|
| I1 | Root/account security audit and final audit report | Existing evidence; final screenshot check |
| I2 | IAM users/groups/policies and access-matrix test outputs | Existing implementation; complete remaining matrix screenshots |
| I3 | S3 bucket/prefix policies, three EC2 role profiles, SSM identity/expiry, policy test output | Existing successful evidence; capture final screenshots before teardown |
| I7 | Contractor disabled, no keys/groups, policy before/after diff, workload roles still pass | Offboarding action done; evidence gaps remain |
| I4 | Partner AssumeRole with external ID, EC2/CloudWatch allowed, S3 denied | Pending partner |
| I5 | Four developers' own/other squad allow/deny matrix plus fifth developer | Pending |
| I6 | Bounded workload role and seven red-team denials plus novel path | Pending instructor sandbox |
| I8 | Six incident before/after test results | Pending instructor sandbox |
| N1 | CIDR plan and overlap checker PASS | Pending |
| N2 | VPC, nine subnets, route tables and associations | Pending |
| N3 | Regional NAT/EIPs, app egress, DB isolation, same-day teardown | Pending; billable |
| N4 | SG/NACL matrix and Flow Logs rejected traffic | Pending |
| N5 | SSM shell, DB port-forward and CloudTrail StartSession identity/time | Pending |
| N6 | BPA before/after path matrix, ALB remains available, exact restore | Pending; region-wide control |
| N7 | Four-VPC connectivity matrix, partner-only tasks API, DNS and teardown | Pending; billable |
| N8 | Public IPv4 inventory, IPv6 egress and inbound denial | Pending |
| N9 | Three fault timelines with tool evidence and root cause | Pending partner |
| C1-C9 | Complete when compute track is implemented | Later phase |
| X1 | Capstone go-live checklist and test evidence | Final phase |
