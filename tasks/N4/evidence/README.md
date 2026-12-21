# N4 evidence

Complete `reachability-matrix.csv` with actual result and evidence filename for every row. Use the N2 route tables and N4 security groups.

- Current tester IP: `./get-tester-cidr.sh`; temporarily use the returned /32 as `blocked_cidr`, test, then restore `203.0.113.0/24`.
- Flow Logs: inspect `/aws/vpc/N4-flow-logs`; deliberately break one rule in a controlled window and capture the rejected flow.
- Do not use individual instance IPs in rules. Use security-group references and subnet ACLs.
