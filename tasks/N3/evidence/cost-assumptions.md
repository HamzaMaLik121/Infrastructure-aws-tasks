# N3 cost assumptions

Illustrative comparison for `ap-south-1`, 730 hours/month and 100 GB processed through NAT. Rates used: NAT gateway $0.045 per gateway-hour, NAT data processing $0.045/GB, in-use public IPv4 $0.005/address-hour. The subtotal excludes internet data transfer out, cross-AZ transfer for the single-zonal design, taxes and discounts. Confirm rates in AWS Pricing Calculator on the day of review.

For Regional NAT, AWS bills one NAT Gateway-hour per active AZ. Three active AZs therefore produce 3 × 730 × $0.045 = $98.55/month. The three manual EIPs add 3 × 730 × $0.005 = $10.95/month. 100 GB processed adds $4.50. Subtotal: $114/month.

Three zonal NAT gateways have the same hourly/IP/processing subtotal in this simplified three-AZ comparison, but require three gateways, three route targets and more operational work.

One zonal NAT is cheaper at $41/month before cross-AZ transfer, but it is an AZ dependency and creates cross-AZ traffic from workloads in the other two AZs. It does not satisfy the business availability requirement.

Rates are sourced from AWS's VPC pricing and public IPv4 pricing pages; do not treat this estimate as a final bill forecast.

## Official references
- Regional NAT announcement (Nov 19, 2025): https://aws.amazon.com/about-aws/whats-new/2025/11/aws-nat-gateway-regional-availability/
- Regional NAT behavior and manual/automatic modes: https://docs.aws.amazon.com/vpc/latest/userguide/nat-gateways-regional.html
- Regional NAT per-AZ pricing example: https://aws.amazon.com/vpc/pricing/
- Terraform AWS provider 6.24 `aws_nat_gateway` resource: https://registry.terraform.io/providers/hashicorp/aws/6.24.0/docs/resources/nat_gateway
