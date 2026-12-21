# C3 — PostgreSQL EBS performance test

## Decision record

Compare gp3 baseline (3,000 IOPS/125 MiB/s) against gp3 provisioned 12,000 IOPS/500 MiB/s; compare r6i.2xlarge and c7i.2xlarge instance-side EBS limits before choosing. Terraform creates isolated encrypted benchmark and baseline volumes in one AZ. A fio run on an attached host is required to prove actual performance; volume creation alone is not benchmark evidence. Rough monthly estimate for 100-GiB gp3 baseline is about $8; provisioned performance adds approximately $45 for 9,000 IOPS and $15 for 375 MiB/s in ap-south-1, excluding instance/runtime. ModifyVolume can raise performance online; confirm with fio while mounted. Delete both test volumes after evidence.

## Options and trade-offs

| Option | Money | Performance / resilience | Operations |
|---|---|---|---|
| gp3 with provisioned 12k IOPS / 500 MiB/s on r6i.2xlarge | 100-GiB volume plus IOPS/throughput premiums; moderate instance-hour cost | Meets volume-side target if instance EBS bandwidth and queue depth also permit it | Online ModifyVolume; benchmark with fio |
| io2 or io2 Block Express on r6i.2xlarge | Higher per-GiB and provisioned-IOPS cost | Higher durability/performance consistency for latency-sensitive DB | More expensive; benchmark and validate supported instance family |

**Binding limit:** achieved throughput is the minimum of EBS volume limits, instance EBS bandwidth/IOPS, and workload queue depth. Compare r6i.2xlarge with c7i.2xlarge before final selection.

## Deployment assumptions

- Region: `ap-south-1` (PDF region).
- Tags: `Project=bootcamp`, `Owner=Hamza`, `Env=lab`.
- Terraform scripts create a plan only. Review cost and blast radius before manual apply.
- Never mark acceptance evidence passed until the AWS command output and timestamp are captured.

## Verification

See `evidence/acceptance-checklist.md` and task scripts. Local validation is not proof of deployed behavior.
