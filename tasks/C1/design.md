# C1 — Secure regional launch baseline

## Decision record

Use account/region EC2 metadata defaults with IMDSv2 required and EBS encryption-by-default; AWS Config REQUIRED_TAGS detects non-compliant launches. Alternative: enforce via Organizations SCP, which is stronger but requires org-level authority and can lock out workloads. Config is selected for this standalone lab. Cost: Config recorder/config items are usage-billed; S3 evidence bucket is low-volume. Acceptance is not proven until an insecure launch is rejected, IMDS tokenless request fails, an encrypted volume is created, and an untagged instance appears NON_COMPLIANT. Region ap-south-1 is used as the PDF requires.

## Options and trade-offs

| Option | Money | Resilience / security | Operations |
|---|---|---|---|
| Regional metadata defaults + EBS encryption + Config rule + optional IAM deny policy | Low-to-moderate Config usage; no always-on compute | IMDSv2 and encryption defaults; explicit insecure launches denied for principals with attached policy; Config detects missing tags | Fits standalone account; IAM role attachment must be scoped deliberately |
| Organizations SCP + AWS Config | Low Config cost; no per-instance runtime | Strong organization-wide deny across accounts | Requires AWS Organizations authority and careful exception design |

**Chosen:** first option for the lab; attach the generated deny policy to the actual launch role via `enforcement_role_name`.

## Deployment assumptions

- Region: `ap-south-1` (PDF region).
- Tags: `Project=bootcamp`, `Owner=Hamza`, `Env=lab`.
- Terraform scripts create a plan only. Review cost and blast radius before manual apply.
- Never mark acceptance evidence passed until the AWS command output and timestamp are captured.

## Verification

See `evidence/acceptance-checklist.md` and task scripts. Local validation is not proof of deployed behavior.
