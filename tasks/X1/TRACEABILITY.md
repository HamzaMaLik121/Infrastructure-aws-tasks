# X1 requirements traceability

| Business requirement | Architecture decision | Automated / repeatable check | Evidence status |
|---|---|---|---|
| 300 customers and 15k lookups/day with 5x rush | ALB + multi-AZ ASG + target tracking and scheduled campaign capacity | `tests/load/k6-smoke.js`, C5 ASG inspection script | Pending AWS load run |
| Delivery photos and logs in object storage | Private encrypted S3 log bucket and separate versioned encrypted delivery-photo bucket; S3 lifecycle expiry | `aws s3api get-bucket-encryption`, `aws s3api get-public-access-block`, POST a test photo to `/photos?key=...`, inspect S3 object and uploaded instance log | Pending AWS deployment |
| PostgreSQL database | RDS PostgreSQL in isolated DB subnets, public access disabled, SG ingress from app SG only | `curl https://HOST/db/health`; `aws rds describe-db-instances`; inspect DB SG and subnet routes | Pending AWS deployment |
| AZ failure tolerance | ALB and ASGs span three AZs; C9 runbook removes impaired AZ and rebuilds capacity | C9 runbook + k6 in each game-day phase | Pending approved game day |
| RPO <=24h and RTO <=4h; copy outside primary region | X1 RDS tagged `BackupPlan=C4`; C4 daily backup + cross-region copy to ap-southeast-1; weekly retention | C4 restore drill and measured restore stopwatch | Pending AWS restore drill |
| No public admin ports | SSM Session Manager; no SSH/RDP ingress in app SG | `aws ec2 describe-instances`; `aws ec2 describe-security-groups`; SSM start-session | Pending AWS deployment |
| Database never internet reachable | Isolated DB subnets without IGW/NAT route; RDS `publicly_accessible=false` | Inspect RDS public flag, DB subnet route tables and SG | Pending AWS deployment |
| Partner API only / static customer IP allowlist | ALB API ingress behind Global Accelerator static IPv4 addresses | `aws globalaccelerator describe-accelerator`; C8 endpoint test | Pending certificate and AWS deployment |
| TLS and 10% canary | ACM certificate input, TLS 1.2+ ALB policy, 90/10 weighted stable/canary target groups | C8 TLS/legacy tests and 200-client k6 run | Certificate ARN and AWS run pending |
| In-flight requests drain | 30-second ALB target deregistration delay and ASG termination lifecycle hook | k6 `/slow?seconds=20` during scale-in | Pending AWS scale-in test |
| Release rollback | Stable/canary target groups and 100%-stable rollback script | C7 rollback script + listener history and k6 error rate | Manual rollback script provided; automatic trigger remains future enhancement |
