# Reusable Terraform modules

These modules are reusable building blocks, not automatic deployments. Task roots should call them only when their acceptance criteria fit.

- `iam`: existing account password-policy baseline; task-specific identity boundaries remain in their own task folders.
- `vpc`: 3-AZ VPC with public/app/database subnet tiers and route tables.
- `ec2`: EC2 instance with IMDSv2 required and encrypted gp3 root volume.
- `autoscaling`: launch template and ASG with optional instance profile and target groups.
- `alb`: ALB, target group, HTTP redirect and optional HTTPS listener.
- `backup`: AWS Backup vault, schedule, tag selection and optional cross-region copy.

- `rahbar-platform`: Rahbar demo VPC, ALB, stable/canary ASGs, SSM, S3, RDS, Global Accelerator and optional automatic rollback stack used by C5-C9/X1.
