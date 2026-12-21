# C2 — Immutable release delivery

## Decision record

Use versioned S3 as the immutable artifact store, SSM Parameter Store as the single current-release pointer, and a versioned SSM Command document to set/report a release on managed instances. Alternative: bake every release into a new AMI; that gives stronger immutability but slower build/rollback. The chosen approach separates boot from deployment and retains S3 object versions for rollback. Cost: S3 storage/requests and Parameter Store standard parameters are low cost; SSM command usage is free for standard Run Command quotas. Evidence must measure boot-to-healthy before/after and map each instance to its release.

## Options and trade-offs

| Option | Money | Resilience / rollback | Operations |
|---|---|---|---|
| Versioned S3 artifacts + Parameter Store pointer + SSM Run Command | Low S3/SSM usage | Prior artifacts remain versioned; rollback changes one pointer and reruns the same document | No AMI rebuild for every release; requires managed instances |
| Immutable AMI per release + launch-template version | More image build/storage effort | Strong immutable boot artifact and fast rollback to prior LT version | Slower release bake; requires image pipeline |

**Chosen:** S3 + SSM for a clean separation between boot and release delivery; use AMIs for hardened production golden images.

## Deployment assumptions

- Region: `ap-south-1` (PDF region).
- Tags: `Project=bootcamp`, `Owner=Hamza`, `Env=lab`.
- Terraform scripts create a plan only. Review cost and blast radius before manual apply.
- Never mark acceptance evidence passed until the AWS command output and timestamp are captured.

## Verification

See `evidence/acceptance-checklist.md` and task scripts. Local validation is not proof of deployed behavior.
