# =============================================================================
# Task N8 — The cost of IPv4
# What this task does:
# Adds an IPv6 CIDR to the N2 VPC and an egress-only internet gateway, then routes ::/0 for the app
# route tables. Instances can reach the internet over IPv6 outbound only, so we can remove public IPv4
# addresses.
# Status: not applied yet. Needs N2 applied first.
# Build: ./build.sh makes a PLAN only (no apply). Review it, then apply by hand.
# Evidence: save command output and screenshots in evidence/ after apply.
# =============================================================================

data "aws_vpc" "dev" {
  filter {
    name   = "tag:Name"
    values = [var.vpc_name_tag]
  }
}

data "aws_route_tables" "app" {
  vpc_id = data.aws_vpc.dev.id

  filter {
    name   = "tag:Tier"
    values = ["app"]
  }
}

resource "aws_vpc_ipv6_cidr_block_association" "dev" {
  vpc_id                           = data.aws_vpc.dev.id
  assign_generated_ipv6_cidr_block = true
}

resource "aws_egress_only_internet_gateway" "dev" {
  vpc_id = data.aws_vpc.dev.id

  tags = merge(local.common_tags, {
    Name = "N8-egress-only-igw"
    Task = "N8"
  })
}

resource "aws_route" "app_ipv6_default" {
  for_each = toset(data.aws_route_tables.app.ids)

  route_table_id              = each.value
  destination_ipv6_cidr_block = "::/0"
  egress_only_gateway_id      = aws_egress_only_internet_gateway.dev.id

  depends_on = [
    aws_vpc_ipv6_cidr_block_association.dev
  ]
}
