# C8 — TLS ingress, stable addresses and canary traffic

## Decision record

Use ALB with TLS 1.2+ policy, HTTP-to-HTTPS redirect when an ACM certificate is supplied, stable/canary target groups weighted 90/10, 30-second deregistration, and Global Accelerator static anycast IPv4 addresses for customer allowlists. Alternative: NLB with static EIPs gives fixed addresses but lacks native HTTP path routing and weighted target groups; ALB+Global Accelerator is selected. App reads X-Forwarded-For and logs the original client IP. Certificate ARN is a required deployment input for HTTPS acceptance; without it Terraform intentionally leaves the HTTP listener in lab mode. GA adds a fixed hourly/data-transfer cost; ALB and LCU costs also apply.

## Options and trade-offs

| Option | Money | Resilience / fit | Operations |
|---|---|---|---|
| ALB + Global Accelerator | ALB/LCU plus accelerator hourly and data transfer | Static anycast IPv4s, HTTP routing, weighted target groups, TLS policy | Best fit for HTTP API and stable allowlist addresses |
| NLB + per-AZ Elastic IPs | NLB and EIP charges | Stable static addresses and high L4 throughput | No native HTTP path routing or weighted HTTP canary without extra components |

**Chosen:** ALB + Global Accelerator because the task needs HTTPS redirect, legacy path and 10% HTTP canary.

## Deployment assumptions

- Region: `ap-south-1` (PDF region).
- Tags: `Project=bootcamp`, `Owner=Hamza`, `Env=lab`.
- Terraform scripts create a plan only. Review cost and blast radius before manual apply.
- Never mark acceptance evidence passed until the AWS command output and timestamp are captured.

## Verification

See `evidence/acceptance-checklist.md` and task scripts. Local validation is not proof of deployed behavior.
