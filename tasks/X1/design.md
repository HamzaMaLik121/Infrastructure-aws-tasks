# X1 — Rahbar integrated go-live design

## Decision record

The capstone combines VPC segmentation, public ALB ingress, private PostgreSQL, SSM-managed EC2, encrypted gp3 root volumes, IMDSv2, stable/canary ASGs, S3 log retention and a separate versioned delivery-photo bucket and Global Accelerator static ingress addresses. App instances are in public subnets only to obtain outbound package access for this disposable lab; their security group accepts port 8080 only from the ALB. The database is in isolated subnets with no default route and is not publicly accessible. Production follow-up: private app subnets plus per-AZ NAT or VPC endpoints, Multi-AZ RDS, customer-owned ACM certificate, CloudWatch alarms and automated rollback. Alternative A: ALB+ASG+RDS (chosen, flexible and clear); Alternative B: ECS Fargate+Aurora (less host management but more platform change). Rough lab cost: 3x t3.micro around $23/month, ALB around $16/month before LCU, db.t4g.micro roughly $12/month plus 20-GiB storage, Global Accelerator around $18/month plus transfer, EBS/S3/backup/data transfer extra; plan around $65–100/month if left running. Use AWS Pricing Calculator for the exact region and hours. Clean build and teardown are scripted but must be run and evidenced in the AWS account; no AWS deployment has been performed by this package.

## Options and trade-offs

| Option | Money | Resilience / fit | Operations |
|---|---|---|---|
| ALB + EC2 ASGs + RDS PostgreSQL + S3 + AWS Backup | Moderate fixed ALB/GA/RDS/EC2 cost; can be stopped after lab | Multi-AZ app tier, isolated DB, explicit backup and weighted release path | Familiar AWS primitives; EC2 patching remains customer-owned |
| ECS Fargate + Aurora + S3 + AWS Backup | Less host management; task/Aurora pricing can be higher or lower by load | Managed task placement and Aurora HA options | More container/platform change, less EC2-level control |

**Chosen:** EC2/ALB/RDS because it integrates the assignment's IAM, EC2, EBS, ASG, and load-balancer learning objectives.

## Deployment assumptions

- Region: `ap-south-1` (PDF region).
- Tags: `Project=bootcamp`, `Owner=Hamza`, `Env=lab`.
- Terraform scripts create a plan only. Review cost and blast radius before manual apply.
- Never mark acceptance evidence passed until the AWS command output and timestamp are captured.

## Verification

See `evidence/acceptance-checklist.md` and task scripts. Local validation is not proof of deployed behavior.
