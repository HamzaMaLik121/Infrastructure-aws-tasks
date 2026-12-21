# =============================================================================
# Task N2 — The VPC layout
# What this task does:
# Creates one VPC 10.0.0.0/16 across 3 AZs with 9 subnets: 3 public /24, 3 private app /20 and 3
# private DB /24, plus an internet gateway, route tables and associations.
# Status: not applied yet. This is the base for N3, N4, N6, N7 and N8.
# Build: ./build.sh makes a PLAN only (no apply). Review it, then apply by hand.
# Evidence: save command output and screenshots in evidence/ after apply.
# =============================================================================

data "aws_availability_zones" "available" {
  state = "available"
}

locals {
  azs = slice(data.aws_availability_zones.available.names, 0, 3)

  subnets = {
    public_a = { cidr = "10.0.0.0/24", az = local.azs[0], tier = "public" }
    public_b = { cidr = "10.0.1.0/24", az = local.azs[1], tier = "public" }
    public_c = { cidr = "10.0.2.0/24", az = local.azs[2], tier = "public" }
    app_a    = { cidr = "10.0.16.0/20", az = local.azs[0], tier = "app" }
    app_b    = { cidr = "10.0.32.0/20", az = local.azs[1], tier = "app" }
    app_c    = { cidr = "10.0.48.0/20", az = local.azs[2], tier = "app" }
    db_a     = { cidr = "10.0.64.0/24", az = local.azs[0], tier = "database" }
    db_b     = { cidr = "10.0.65.0/24", az = local.azs[1], tier = "database" }
    db_c     = { cidr = "10.0.66.0/24", az = local.azs[2], tier = "database" }
  }

  app_ipv6_indices = {
    app_a = 0
    app_b = 1
    app_c = 2
  }
}

resource "aws_vpc" "dev" {
  cidr_block           = "10.0.0.0/16"
  enable_dns_support   = true
  enable_dns_hostnames = true

  tags = merge(local.common_tags, {
    Name = "N2-mumbai-dev"
    Task = "N2"
  })
}

resource "aws_internet_gateway" "dev" {
  vpc_id = aws_vpc.dev.id

  tags = merge(local.common_tags, {
    Name = "N2-igw"
  })
}

resource "aws_subnet" "tier" {
  for_each = local.subnets

  vpc_id                  = aws_vpc.dev.id
  cidr_block              = each.value.cidr
  availability_zone       = each.value.az
  map_public_ip_on_launch = false

  ipv6_cidr_block = (
    var.enable_app_ipv6 && each.value.tier == "app"
    ? cidrsubnet(var.vpc_ipv6_cidr, 8, local.app_ipv6_indices[each.key])
    : null
  )

  assign_ipv6_address_on_creation = (
    var.enable_app_ipv6 && each.value.tier == "app"
  )

  tags = merge(local.common_tags, {
    Name = "N2-${each.key}"
    Tier = each.value.tier
    Task = "N2"
  })
}

resource "aws_route_table" "public" {
  vpc_id = aws_vpc.dev.id

  tags = merge(local.common_tags, {
    Name = "N2-public-rt"
  })
}

resource "aws_route" "public_default" {
  route_table_id         = aws_route_table.public.id
  destination_cidr_block = "0.0.0.0/0"
  gateway_id             = aws_internet_gateway.dev.id
}

resource "aws_route_table_association" "public" {
  for_each = {
    for key, subnet in local.subnets :
    key => subnet if subnet.tier == "public"
  }

  subnet_id      = aws_subnet.tier[each.key].id
  route_table_id = aws_route_table.public.id
}

resource "aws_route_table" "private" {
  for_each = {
    for key, subnet in local.subnets :
    key => subnet if subnet.tier != "public"
  }

  vpc_id = aws_vpc.dev.id

  tags = merge(local.common_tags, {
    Name = "N2-${each.key}-rt"
    Tier = each.value.tier
  })
}

resource "aws_route_table_association" "private" {
  for_each = aws_route_table.private

  subnet_id      = aws_subnet.tier[each.key].id
  route_table_id = each.value.id
}
