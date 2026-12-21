# N8 public IPv4 retirement plan

Use the inventory script before proposing any release. Do not release addresses automatically.

| Resource | IPv4 dependency | Candidate action | Validation before change |
|---|---|---|---|
| Unattached Elastic IP | Public IPv4 hourly charge, no workload | Release only after owner confirms it is not reserved for a future change | Confirm `AssociationId` absent and no IaC/state reference |
| EC2 app instance | Public IPv4 if launched in public subnet | Move to private app subnet and route egress through N3 NAT | Confirm SSM access and NAT egress first |
| Public ALB/NLB | Public IPv4 at edge | Keep IPv4 if clients require IPv4; consider dual-stack IPv6 when all clients/DNS/TLS support it | Verify client compatibility, DNS TTL and health checks |
| NAT Gateway | Public EIP(s) for IPv4 egress | Keep stable EIPs if partner allowlists them; do not release during migration | Update partner allowlist and verify every AZ egress path |
| Database | Must not have public IPv4 | Keep private; use SSM port forwarding for administration | Verify no public route/IP and app-only SG ingress |

After the audit, list which addresses are retained, released or replaced and why. Include the current AWS public IPv4 price and monthly estimate from the inventory output.
