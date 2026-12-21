output "regional_nat_gateway_id" {
  value = aws_nat_gateway.regional.id
}
output "registered_egress_ipv4_addresses" {
  value = { for az, eip in aws_eip.regional : az => eip.public_ip }
}
