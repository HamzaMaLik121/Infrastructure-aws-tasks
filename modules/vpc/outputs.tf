output "vpc_id" { value = aws_vpc.this.id }
output "internet_gateway_id" { value = aws_internet_gateway.this.id }
output "public_subnet_ids" { value = [for s in aws_subnet.public : s.id] }
output "app_subnet_ids" { value = [for s in aws_subnet.app : s.id] }
output "database_subnet_ids" { value = [for s in aws_subnet.database : s.id] }
output "app_route_table_ids" { value = { for k, v in aws_route_table.app : k => v.id } }
output "database_route_table_ids" { value = { for k, v in aws_route_table.database : k => v.id } }
