output "test_instance_id" {
  value = aws_instance.test.id
}
output "test_public_ip" {
  value = aws_instance.test.public_ip
}
output "test_subnet_id" {
  value = aws_subnet.test_outside_public_tier.id
}
