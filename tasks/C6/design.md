# C6 — Health-gated launch and graceful drain

## Decision record

ALB target health checks prevent unready instances receiving traffic; target-group deregistration delay is 30 seconds; ASG termination lifecycle hook provides a 120-second coordination window; instance shutdown uploads app logs to private S3. Alternative: ECS managed draining is simpler for container workloads, but the assignment is EC2/ASG focused. Faster launch comes from a baked AMI rather than installing packages at boot; this demo installs a tiny service at launch and is intentionally a baseline. Cost is extra warm capacity and S3 log storage. Prove a 20-second /slow request survives scale-in and terminated-instance logs exist.

## Options and trade-offs

| Option | Money | Resilience / fit | Operations |
|---|---|---|---|
| ALB deregistration delay + ASG lifecycle hook + shutdown S3 upload | Small S3 and temporary overlap capacity cost | Allows in-flight requests to finish and captures terminated-node logs | Requires correct hook timing and shutdown service |
| ECS service draining + managed log driver | Additional ECS configuration, potentially simpler at scale | Native task draining and log routing | Better for container-native fleet, but moves away from EC2 task focus |

**Chosen:** ALB/ASG because the assignment specifically tests EC2 lifecycle behavior.

## Deployment assumptions

- Region: `ap-south-1` (PDF region).
- Tags: `Project=bootcamp`, `Owner=Hamza`, `Env=lab`.
- Terraform scripts create a plan only. Review cost and blast radius before manual apply.
- Never mark acceptance evidence passed until the AWS command output and timestamp are captured.

## Verification

See `evidence/acceptance-checklist.md` and task scripts. Local validation is not proof of deployed behavior.
