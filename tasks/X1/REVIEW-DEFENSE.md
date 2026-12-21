# 20-minute design review outline

1. **0–3 min — Requirements:** explain 300 customers, 15k daily lookups, 5x spikes, PostgreSQL, delivery-photo object storage, 24h RPO/4h RTO and partner restrictions.
2. **3–7 min — Identity and access:** named IAM identities, role-based EC2 access, IMDSv2, SSM instead of public SSH, and tag-based ownership.
3. **7–11 min — Network and compute:** VPC/subnet boundaries, ALB ingress, stable/canary ASGs, three-AZ placement, app-to-database security-group path, no public database route.
4. **11–15 min — Data and recovery:** encrypted EBS/RDS/S3, AWS Backup daily/weekly retention, cross-region copy, restore test and RTO/RPO evidence.
5. **15–18 min — Release and failure handling:** API health, legacy route, 90/10 canary, rollback, draining, S3 logs, AZ game-day runbook.
6. **18–20 min — Cost and trade-offs:** show calculator assumptions, identify Global Accelerator/ALB/RDS/EC2 costs, discuss private app subnets + NAT/VPC endpoints as production hardening.

Changed-requirement prompt: if traffic doubles permanently, increase target-tracking capacity and validate RDS connection/IO limits before changing the architecture; if the database must survive an AZ loss, enable Multi-AZ and update the cost estimate; if HTTPS is mandatory, supply a trusted ACM certificate before deployment.
