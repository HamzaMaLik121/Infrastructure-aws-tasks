output "vpc_id" { value = aws_vpc.dev.id }
output "subnets" { value = { for k, v in aws_subnet.tier : k => { id = v.id, cidr = v.cidr_block, az = v.availability_zone } } }
output "private_route_table_ids" { value = { for k, v in aws_route_table.private : k => v.id } }
