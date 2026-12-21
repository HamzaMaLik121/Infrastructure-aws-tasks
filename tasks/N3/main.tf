# =============================================================================
# Task N3 — Internet egress for private servers
# What this task does:
# Adds a Regional NAT gateway with one EIP per AZ and a 0.0.0.0/0 route for the private app subnets.
# Private servers get outbound internet only; inbound is not possible.
# Status: not applied yet. It is billable (NAT + EIP). Test and tear down in the same sitting.
# Build: ./build.sh makes a PLAN only (no apply). Review it, then apply by hand.
# Evidence: save command output and screenshots in evidence/ after apply.
# =============================================================================

data "aws_vpc" "dev" {
  filter {
    name   = "tag:Name"
    values = [var.vpc_name_tag]
  }
}
data "aws_internet_gateway" "dev" {
  filter {
    name   = "attachment.vpc-id"
    values = [data.aws_vpc.dev.id]
  }
}
data "aws_route_tables" "app" {
  vpc_id = data.aws_vpc.dev.id
  filter {
    name   = "tag:Tier"
    values = ["app"]
  }
}
data "aws_availability_zones" "available" {
  state = "available"
}
locals {
  nat_azs = toset(slice(data.aws_availability_zones.available.names, 0, 3))
}
resource "aws_eip" "regional" {
  for_each = local.nat_azs
  domain   = "vpc"
  tags     = merge(local.common_tags, { Name = "N3-egress-${each.key}", Task = "N3" })
}
resource "aws_nat_gateway" "regional" {
  vpc_id            = data.aws_vpc.dev.id
  availability_mode = "regional"
  connectivity_type = "public"
  dynamic "availability_zone_address" {
    for_each = aws_eip.regional
    content {
      availability_zone = availability_zone_address.key
      allocation_ids    = [availability_zone_address.value.id]
    }
  }
  tags       = merge(local.common_tags, { Name = "N3-regional-nat", Task = "N3" })
  depends_on = [data.aws_internet_gateway.dev]
}
resource "aws_route" "app_default" {
  for_each               = toset(data.aws_route_tables.app.ids)
  route_table_id         = each.value
  destination_cidr_block = "0.0.0.0/0"
  nat_gateway_id         = aws_nat_gateway.regional.id
}
