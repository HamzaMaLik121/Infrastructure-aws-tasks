# Application Load Balancer module

Creates an internet-facing ALB, HTTP target group and listener. If `certificate_arn` is supplied, HTTP redirects to HTTPS and an HTTPS listener forwards to the target group. Without a certificate, HTTP forwards directly.

Required inputs: `name`, `vpc_id`, `subnet_ids`, `security_group_ids`. Optional: `target_port` (8080), `health_check_path` (`/health`), `certificate_arn`, `ssl_policy`, `tags`.

Outputs: ALB ARN/DNS name and target-group ARN.

The caller must register targets (for example via ASG target_group_arns), provide a valid ACM certificate for HTTPS and configure inbound/outbound security-group rules. HTTP-only mode is for lab use, not production.
