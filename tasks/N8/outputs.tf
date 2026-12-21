output "vpc_id" {
  description = "Existing N2 VPC receiving IPv6 support."
  value       = data.aws_vpc.dev.id
}

output "vpc_ipv6_cidr" {
  description = "Amazon-assigned IPv6 CIDR for the N2 VPC."
  value       = aws_vpc_ipv6_cidr_block_association.dev.ipv6_cidr_block
}

output "egress_only_gateway_id" {
  description = "Egress-only internet gateway for outbound IPv6."
  value       = aws_egress_only_internet_gateway.dev.id
}

output "app_ipv6_route_table_ids" {
  description = "App route tables receiving the IPv6 default route."
  value       = sort([for r in aws_route.app_ipv6_default : r.route_table_id])
}
