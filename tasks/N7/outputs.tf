output "transit_gateway_id" {
  value = aws_ec2_transit_gateway.hub.id
}

output "vpc_ids" {
  value = local.vpc_ids
}

output "created_vpc_cidrs" {
  value = { for key, vpc in aws_vpc.additional : key => vpc.cidr_block }
}

output "attachment_subnet_ids" {
  value = { for key, subnet in aws_subnet.attachment : key => subnet.id }
}

output "attachment_ids" {
  value = { for key, attachment in aws_ec2_transit_gateway_vpc_attachment.vpc : key => attachment.id }
}

output "transit_gateway_route_table_ids" {
  value = { for key, table in aws_ec2_transit_gateway_route_table.isolated : key => table.id }
}

output "partner_tasks_api_security_group_id" {
  value = aws_security_group.partner_tasks_api_only.id
}

output "tasks_api_service_subnet_ids" {
  value = { for key, subnet in aws_subnet.tasks_api : key => subnet.id }
}

output "private_hosted_zone_id" {
  value = aws_route53_zone.private.zone_id
}

output "private_hosted_zone_name" {
  value = aws_route53_zone.private.name
}
