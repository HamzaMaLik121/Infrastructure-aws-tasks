# I3 — Identities for Workloads

## Objective

Give three EC2 workloads separate IAM identities and least-privilege
access to a shared S3 bucket. Avoid long-lived access keys.

## Architecture

- AWS Region: ap-south-1
- S3 bucket: `bootcamp-i3-workloads-<account-id>-<region>` (created by Terraform)
- Three EC2 instances: notes-api, tasks-api, nightly-reconciliation
- One IAM role and instance profile per workload
- Private EC2 subnet with outbound access through a NAT Gateway
- NAT Gateway is placed in a public subnet
- No public IPs or inbound security-group rules on workload instances
- SSM Agent uses outbound connectivity to AWS Systems Manager

```mermaid
flowchart TB
    Mac[Administrator workstation]
    SSM[AWS Systems Manager]
    IGW[Internet Gateway]
    NAT[NAT Gateway]
    RT[Private route table]
    subgraph VPC[Default VPC - ap-south-1]
      PUB[Public subnet]
      PRIV[Private workload subnet]
      N[notes-api EC2<br/>I3-notes-api]
      T[tasks-api EC2<br/>I3-tasks-api]
      R[Nightly reconciliation EC2<br/>I3-nightly-reconciliation]
    end
    S3[(Shared S3 bucket)]
    Mac --> SSM
    N --> RT
    T --> RT
    R --> RT
    RT --> NAT
    NAT --> PUB
    PUB --> IGW
    N --> S3
    T --> S3
    R --> S3
    SSM -. outbound agent connection .-> N
    SSM -. outbound agent connection .-> T
    SSM -. outbound agent connection .-> R
```

## S3 access model

| Workload | Reads | Writes |
|---|---|---|
| notes-api | photos/ | photos/ |
| tasks-api | pod/ | pod/ |
| nightly-reconciliation | photos/, pod/ | reports/ |

All workloads are denied bucket listing. Each role is restricted to
the required prefixes and actions.

## Identity and credentials

Each EC2 instance receives temporary credentials through its attached
IAM instance profile. The EC2 Instance Metadata Service v2 (IMDSv2)
provides these credentials to the AWS SDK on the instance.

No permanent access keys are configured on the instances.
Credential expiry evidence is recorded separately without storing
secret keys or session tokens.

## Security controls

- S3 public access blocked.
- S3 server-side encryption enabled.
- S3 bucket versioning enabled.
- Separate workload IAM roles and policies.
- IMDSv2 required.
- Private instances have no public IP.
- Security group has no inbound rules.
- NAT Gateway provides outbound connectivity.
- Systems Manager used for remote administration without SSH.

## Build

From this directory:

```bash
AWS_REGION=ap-south-1 ./build.sh
```

Or:

```bash
terraform init
terraform validate
terraform plan
terraform apply
```

## Tests and evidence

```bash
./test-access.sh
```

Evidence files:

- evidence/access-matrix.md
- evidence/access-matrix.txt
- evidence/policy-validation.txt
- evidence/credential-expiry.txt

## Teardown

Destroy the resources when the lab is finished to avoid ongoing NAT
Gateway and EC2 charges:

```bash
AWS_REGION=ap-south-1 terraform destroy
```

Review the destroy plan and confirm before proceeding.

## Safe script behavior
`build.sh` now validates the three policy documents, runs Terraform format/validate/plan, and never applies automatically. `teardown.sh` shows a destroy plan and requires the exact typed confirmation `DESTROY-I3`. Do not destroy until screenshots and evidence have been captured.
