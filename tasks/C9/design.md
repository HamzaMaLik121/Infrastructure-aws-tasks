# C9 — Availability Zone impairment game day

## Decision record

Runbook removes the impaired AZ from ASG placement, raises desired capacity across the remaining AZs, checks ALB target health and customer error rate, then restores balanced AZ placement after recovery. Alternative: Route 53 failover is useful for regional endpoints but does not rebalance EC2 capacity inside one region. Use the ASG/ALB health plane for AZ impairment. Never inject a real outage before a maintenance window and explicit approval. Evidence must timestamp announcement, first action, traffic shift, capacity rebuild, recovery and return; run k6 in each phase. The included script is a controlled operator action, not autonomous fault injection.

## Options and trade-offs

| Option | Money | Resilience / fit | Operations |
|---|---|---|---|
| Remove impaired AZ subnets from ASG, scale remaining AZs, then restore | Temporary extra EC2 hours | Directly addresses AZ-scoped compute loss in one region | Operator runbook with explicit guardrails and timestamps |
| Route 53 regional failover | Health-check/query costs plus second region capacity | Better for regional failure, not intra-region AZ capacity rebalancing | Requires duplicate regional stack and data replication |

**Chosen:** ASG subnet rebalancing for an AZ game day; keep regional failover as a separate disaster-recovery layer.

## Deployment assumptions

- Region: `ap-south-1` (PDF region).
- Tags: `Project=bootcamp`, `Owner=Hamza`, `Env=lab`.
- Terraform scripts create a plan only. Review cost and blast radius before manual apply.
- Never mark acceptance evidence passed until the AWS command output and timestamp are captured.

## Verification

See `evidence/acceptance-checklist.md` and task scripts. Local validation is not proof of deployed behavior.
