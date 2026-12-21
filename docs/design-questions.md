# Design questions — draft answers for review

The PDF asks five questions in each track. These are concise design positions to defend; add measured costs and account-specific test evidence before submission.

## IAM — I8

1. **Monitoring SaaS reads 40 accounts.** Create one cross-account role per account or a centrally managed permission-set/role pattern, trust only the vendor account and require a unique `sts:ExternalId` for each customer relationship. Record every AssumeRole event in CloudTrail. External ID prevents a confused-deputy mix-up; it is not a secret password.
2. **Developers create execution roles under a ceiling.** Require a platform-owned permissions boundary at `iam:CreateRole`, deny boundary removal/replacement, scope role names and `iam:PassRole` to approved services, and use an Organizations SCP in the managed multi-account environment. Test privilege-escalation paths, not just the happy path.
3. **App in account A reads bucket in account B.** The caller needs an identity policy allowing `s3:GetObject`, and the bucket owner must allow the principal in the bucket resource policy. If KMS encryption is used, the KMS key policy/grant must also allow decrypt. In one account, same-account identity or resource policy can grant access, but explicit denies and boundaries still apply.
4. **Auditor sees configuration but no data.** Start with AWS SecurityAudit/configuration-read actions, then explicitly deny data-plane APIs such as S3 GetObject, DynamoDB GetItem/Query/Scan, Secrets Manager GetSecretValue, SSM GetParameter and RDS Data API reads. Generic ReadOnlyAccess is not a guarantee of data confidentiality because many services classify data retrieval as read-only.
5. **200 staff, 12 accounts, company directory.** Use AWS IAM Identity Center integrated with the corporate identity provider and permission sets assigned to account groups. Use AWS Organizations for account governance. IAM users do not scale well for SSO, lifecycle, MFA and centralized access review. The PDF requires organization/Paid-plan work in the instructor sandbox.

## Networking — N9

1. **Thirty private subnets in three AZs need patch egress.** Compare (a) Regional NAT Gateway with automatic or manual IP allocation, (b) one zonal NAT Gateway per AZ, and (c) one shared zonal NAT Gateway. Regional NAT reduces per-AZ configuration; zonal-per-AZ provides AZ-local routing; one zonal NAT is cheapest baseline but creates an AZ dependency. Compare hourly charges per active AZ plus per-GB processing and IPv4 charges using the current calculator.
2. **Fifteen VPCs reach shared services but not each other.** A full mesh requires 15×14/2 = 105 peerings. Use Transit Gateway with separate route tables/associations so each spoke can route to shared services but not to other spokes.
3. **Partner allowlist and NAT changes.** With zonal NAT, adding an AZ requires a new NAT/EIP and partner allowlist update. Replacing a NAT can change the public IP unless the same EIP is re-associated. Regional NAT manual mode lets the team allocate known EIPs per AZ; those addresses remain stable while the EIPs/NAT configuration are retained.
4. **Account-level guarantee except one DMZ subnet.** Use VPC Block Public Access in `block-ingress` mode and create a narrowly scoped bidirectional exclusion for the approved ALB public subnet. NAT egress remains allowed. It does not block private connectivity over TGW/VPN/peering, application-layer attacks, or traffic through non-AWS paths. The setting is regional/account-wide and requires a controlled maintenance window.
5. **Block an abusive IP range.** Use a Network ACL deny rule at the subnet boundary. Security groups are stateful allow-only filters and do not support explicit deny rules; NACLs are stateless, so return/ephemeral traffic must be handled.

## Compute — C9

1. **Three-hour checkpointable nightly job.** Use Spot capacity for the interruptible batch worker, checkpoint progress to durable storage (S3/EFS or database) frequently, handle the two-minute interruption notice, and requeue/restart from the last checkpoint. Use On-Demand fallback if the business requires a hard completion window.
2. **CPU scaling reacts too late to a six-minute boot.** Cheapest first: (a) bake packages/application into an AMI so boot does not download/install, (b) scheduled or predictive scaling before the known rush, (c) maintain a warm pool or pre-initialized capacity. Measure cost against scale-out-to-healthy time.
3. **40,000 sustained IOPS database.** Evaluate io2 Block Express and an instance with sufficient EBS bandwidth/IOPS; IOPS alone is insufficient. Check throughput, latency, queue depth, instance EBS limits, volume size, durability and monthly provisioned-IOPS cost.
4. **Two fixed customer IPs plus path routing.** Put an NLB with one Elastic IP per AZ at the edge, then forward to an ALB target so the ALB can perform host/path routing. Give customers the NLB EIPs. Replacing app instances does not change those EIPs; replacing/releasing the EIPs or NLB changes the allowlist.
5. **Keep 100% capacity during releases.** Use an Auto Scaling instance refresh or blue/green deployment with minimum healthy capacity at 100% and maximum healthy capacity above 100% (typically 200% for full replacement overlap). This temporarily doubles capacity and cost; target group health checks and rollback alarms must be correct.
