# C5 — Scheduled capacity plus target tracking

## Decision record

Use a multi-AZ stable ASG with CPU target tracking and a separate canary ASG; pre-scale capacity before a known campaign, then return to normal after the peak. Alternative: predictive scaling requires a reliable traffic history; scheduled scaling is deterministic for an announced campaign and easier to defend. The restartable reconciliation worker is in capstone/jobs and atomically checkpoints progress. Cost is EC2 instance-hours plus ALB/LCU; campaign capacity should be time-boxed. Run k6 at 5x expected traffic and record p95/error rate and ASG desired/in-service capacity; no synthetic results are claimed.

## Options and trade-offs

| Option | Money | Resilience / fit | Operations |
|---|---|---|---|
| Scheduled pre-scale + CPU target tracking | Temporary extra EC2 hours during known campaign windows | Deterministic for announced rush; target tracking handles unplanned load | Simple schedule plus metrics |
| Predictive scaling | May keep forecast capacity warm | Useful with stable traffic history; forecasts can miss one-off campaigns | Requires sufficient historical metrics and forecast review |

**Chosen:** scheduled pre-scale for the announced campaign plus target tracking for unexpected variation.

## Deployment assumptions

- Region: `ap-south-1` (PDF region).
- Tags: `Project=bootcamp`, `Owner=Hamza`, `Env=lab`.
- Terraform scripts create a plan only. Review cost and blast radius before manual apply.
- Never mark acceptance evidence passed until the AWS command output and timestamp are captured.

## Verification

See `evidence/acceptance-checklist.md` and task scripts. Local validation is not proof of deployed behavior.
