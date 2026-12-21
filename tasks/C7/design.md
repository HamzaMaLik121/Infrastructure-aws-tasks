# C7 — Canary deployment with health-based rollback

## Decision record

The platform has separate stable and canary target groups/ASGs and a weighted listener action (90/10 when HTTPS is enabled). Health checks gate target registration; the rollback script switches traffic to 100% stable. Alternative: CodeDeploy blue/green offers native lifecycle hooks and deployment history but adds service configuration and cost. The selected simple ALB mechanism makes traffic weights explicit. A CloudWatch canary-target 5xx alarm emits an EventBridge state-change event that invokes a least-privilege Lambda to switch the listener to 100% stable. The C7 root enables a deliberately bad canary response so the trigger can be demonstrated; remove `simulate_bad_canary` after the exercise. Keep at least 2 stable instances while canary is tested.

## Options and trade-offs

| Option | Money | Resilience / fit | Operations |
|---|---|---|---|
| Weighted ALB target groups + CloudWatch/EventBridge/Lambda rollback | Existing ALB/ASG plus small Lambda/metrics usage | 90/10 canary; 5xx alarm switches listener to stable | Simple, observable, custom rollback function |
| CodeDeploy blue/green deployment group | CodeDeploy service plus temporary doubled capacity | Native deployment lifecycle and rollback hooks | More deployment configuration; strong release history |

**Chosen:** weighted ALB plus event-driven rollback for transparent control; CodeDeploy is a valid production alternative.

## Deployment assumptions

- Region: `ap-south-1` (PDF region).
- Tags: `Project=bootcamp`, `Owner=Hamza`, `Env=lab`.
- Terraform scripts create a plan only. Review cost and blast radius before manual apply.
- Never mark acceptance evidence passed until the AWS command output and timestamp are captured.

## Verification

See `evidence/acceptance-checklist.md` and task scripts. Local validation is not proof of deployed behavior.
