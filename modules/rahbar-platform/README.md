# rahbar-platform module

Reusable Rahbar demo application stack used by C5-C9 and X1.

## Resources

- Three-AZ VPC with public ALB subnets, private application subnets (NAT egress per AZ) and isolated database subnets.
- Public ALB, stable and canary target groups, weighted 90/10 routing, health checks and 30-second deregistration delay.
- Stable/canary EC2 Auto Scaling groups, IMDSv2 required, encrypted gp3 roots, SSM managed instance profile, target tracking and rolling instance refresh.
- Private S3 log bucket; when `enable_database=true`, a separate versioned/private/encrypted delivery-photo bucket, PostgreSQL RDS, Secrets Manager DB credentials and app-side DB health check.
- Optional Global Accelerator (provider alias `aws.global`, configured in `us-west-2` because that is the only Global Accelerator control-plane endpoint) for stable anycast IPv4 ingress.
- Optional CloudWatch/EventBridge/Lambda canary rollback.

## Security and lab assumptions

App instances now run in private subnets with no public IPs; outbound internet uses one NAT gateway per AZ. Their security group accepts TCP/8080 only from the ALB. The RDS tier is in isolated subnets with `publicly_accessible=false`, `multi_az=true` and ingress only from the app security group. For production, use a customer-trusted ACM certificate, add authentication/authorization to photo uploads, and review NAT cost.

The module expects `capstone/rahbar-api/server.py` and `capstone/rollback/rollback.zip` to remain at their repository-relative paths. Terraform state contains the database password/secret material; protect state and do not commit it.
