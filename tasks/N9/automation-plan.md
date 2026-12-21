# N9 — Next-game-day automation plan

Complete this after the three partner faults are identified; do not invent an automated remediation before the actual root cause is known.

| Fault pattern | Detection | Evidence enrichment | Safe automation |
|---|---|---|---|
| Route/attachment drift | AWS Config rules and CloudWatch alarm on failed synthetic path | Snapshot route tables, TGW attachments, NACLs and SGs | EventBridge invokes an SSM Automation runbook that validates intended route before a human-approved change |
| Security-group/NACL regression | VPC Flow Logs rejected traffic metric filter and alert | CloudWatch Logs Insights query, Reachability Analyzer path | Create an incident ticket and attach analysis output; no auto-open of inbound ports |
| NAT/egress/DNS failure | Synthetic canary from private app subnet; alarm on DNS/TCP/HTTPS failure | Capture DNS result, route table, NAT state and Flow Logs | SSM Automation restarts only a known failed agent or restores a reviewed route; otherwise page operator |

## Game-day exit criteria
- Every fault has a measured start/end time and minutes to resolution.
- The actual failed path and the blocking component are recorded.
- A least-privilege fix is tested.
- Any temporary Reachability Analyzer path is deleted.
- Automation is tested in a non-production sandbox and has a manual approval/rollback path.
