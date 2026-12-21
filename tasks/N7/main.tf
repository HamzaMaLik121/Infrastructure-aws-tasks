# =============================================================================
# Task N7 — Connecting partner and shared-services VPCs
# What this task does:
# Builds a Transit Gateway hub that joins the dev VPC, shared-services VPCs and the partner VPC, with
# route tables, routes, security groups and Route 53 private DNS records.
# Status: not applied yet. Needs partner details and N2 first. It is billable.
# Build: ./build.sh makes a PLAN only (no apply). Review it, then apply by hand.
# Evidence: save command output and screenshots in evidence/ after apply.
# =============================================================================

data "aws_vpc" "dev" {
  filter {
    name   = "tag:Name"
    values = ["N2-mumbai-dev"]
  }
}

data "aws_availability_zones" "available" {
  state = "available"
}

locals {
  common_tags = {
    Project = var.project
    Owner   = var.owner
    Env     = var.environment
    Task    = "N7"
  }

  additional_vpcs = {
    prod    = "10.2.0.0/16"
    shared  = "10.3.0.0/16"
    partner = "10.100.0.0/16"
  }

  vpc_ids = merge(
    { dev = data.aws_vpc.dev.id },
    { for key, vpc in aws_vpc.additional : key => vpc.id }
  )

  attachment_subnets = {
    "dev-a"     = { vpc = "dev", cidr = "10.0.72.0/28", az = data.aws_availability_zones.available.names[0] }
    "dev-b"     = { vpc = "dev", cidr = "10.0.72.16/28", az = data.aws_availability_zones.available.names[1] }
    "dev-c"     = { vpc = "dev", cidr = "10.0.72.32/28", az = data.aws_availability_zones.available.names[2] }
    "prod-a"    = { vpc = "prod", cidr = "10.2.0.0/28", az = data.aws_availability_zones.available.names[0] }
    "prod-b"    = { vpc = "prod", cidr = "10.2.0.16/28", az = data.aws_availability_zones.available.names[1] }
    "prod-c"    = { vpc = "prod", cidr = "10.2.0.32/28", az = data.aws_availability_zones.available.names[2] }
    "shared-a"  = { vpc = "shared", cidr = "10.3.0.0/28", az = data.aws_availability_zones.available.names[0] }
    "shared-b"  = { vpc = "shared", cidr = "10.3.0.16/28", az = data.aws_availability_zones.available.names[1] }
    "shared-c"  = { vpc = "shared", cidr = "10.3.0.32/28", az = data.aws_availability_zones.available.names[2] }
    "partner-a" = { vpc = "partner", cidr = "10.100.0.0/28", az = data.aws_availability_zones.available.names[0] }
    "partner-b" = { vpc = "partner", cidr = "10.100.0.16/28", az = data.aws_availability_zones.available.names[1] }
    "partner-c" = { vpc = "partner", cidr = "10.100.0.32/28", az = data.aws_availability_zones.available.names[2] }
  }

  tasks_api_subnets = {
    "api-a" = { cidr = "10.0.80.0/24", az = data.aws_availability_zones.available.names[0] }
    "api-b" = { cidr = "10.0.81.0/24", az = data.aws_availability_zones.available.names[1] }
    "api-c" = { cidr = "10.0.82.0/24", az = data.aws_availability_zones.available.names[2] }
  }
}

resource "aws_vpc" "additional" {
  for_each             = local.additional_vpcs
  cidr_block           = each.value
  enable_dns_support   = true
  enable_dns_hostnames = true

  tags = merge(local.common_tags, {
    Name = "N7-${each.key}"
  })
}

resource "aws_subnet" "attachment" {
  for_each          = local.attachment_subnets
  vpc_id            = local.vpc_ids[each.value.vpc]
  cidr_block        = each.value.cidr
  availability_zone = each.value.az

  tags = merge(local.common_tags, {
    Name = "N7-${each.key}-tgw-attachment"
    Tier = "transit-attachment"
  })
}

resource "aws_ec2_transit_gateway" "hub" {
  description                     = "N7 isolated dev, prod, shared and partner connectivity"
  default_route_table_association = "disable"
  default_route_table_propagation = "disable"
  dns_support                     = "enable"

  tags = merge(local.common_tags, {
    Name = "N7-rahbar-tgw"
  })
}

resource "aws_ec2_transit_gateway_vpc_attachment" "vpc" {
  for_each           = local.vpc_ids
  transit_gateway_id = aws_ec2_transit_gateway.hub.id
  vpc_id             = each.value

  subnet_ids = [
    for key in sort(keys(local.attachment_subnets)) :
    aws_subnet.attachment[key].id
    if local.attachment_subnets[key].vpc == each.key
  ]

  dns_support = "enable"

  tags = merge(local.common_tags, {
    Name = "N7-${each.key}-attachment"
  })
}

resource "aws_ec2_transit_gateway_route_table" "isolated" {
  for_each           = toset(["dev", "prod", "shared", "partner"])
  transit_gateway_id = aws_ec2_transit_gateway.hub.id

  tags = merge(local.common_tags, {
    Name = "N7-${each.key}-route-table"
  })
}

resource "aws_ec2_transit_gateway_route_table_association" "vpc" {
  for_each = local.vpc_ids

  transit_gateway_attachment_id  = aws_ec2_transit_gateway_vpc_attachment.vpc[each.key].id
  transit_gateway_route_table_id = aws_ec2_transit_gateway_route_table.isolated[each.key].id
}

# Dev and prod can reach shared services, but not each other.
resource "aws_ec2_transit_gateway_route" "dev_to_shared" {
  destination_cidr_block         = "10.3.0.0/16"
  transit_gateway_route_table_id = aws_ec2_transit_gateway_route_table.isolated["dev"].id
  transit_gateway_attachment_id  = aws_ec2_transit_gateway_vpc_attachment.vpc["shared"].id
}

resource "aws_ec2_transit_gateway_route" "prod_to_shared" {
  destination_cidr_block         = "10.3.0.0/16"
  transit_gateway_route_table_id = aws_ec2_transit_gateway_route_table.isolated["prod"].id
  transit_gateway_attachment_id  = aws_ec2_transit_gateway_vpc_attachment.vpc["shared"].id
}

resource "aws_ec2_transit_gateway_route" "shared_to_dev" {
  destination_cidr_block         = "10.0.0.0/16"
  transit_gateway_route_table_id = aws_ec2_transit_gateway_route_table.isolated["shared"].id
  transit_gateway_attachment_id  = aws_ec2_transit_gateway_vpc_attachment.vpc["dev"].id
}

resource "aws_ec2_transit_gateway_route" "shared_to_prod" {
  destination_cidr_block         = "10.2.0.0/16"
  transit_gateway_route_table_id = aws_ec2_transit_gateway_route_table.isolated["shared"].id
  transit_gateway_attachment_id  = aws_ec2_transit_gateway_vpc_attachment.vpc["prod"].id
}

# Partner can route only to the dedicated tasks-api subnets.
resource "aws_ec2_transit_gateway_route" "partner_to_api" {
  for_each = local.tasks_api_subnets

  destination_cidr_block         = each.value.cidr
  transit_gateway_route_table_id = aws_ec2_transit_gateway_route_table.isolated["partner"].id
  transit_gateway_attachment_id  = aws_ec2_transit_gateway_vpc_attachment.vpc["dev"].id
}

resource "aws_ec2_transit_gateway_route" "dev_to_partner" {
  destination_cidr_block         = "10.100.0.0/16"
  transit_gateway_route_table_id = aws_ec2_transit_gateway_route_table.isolated["dev"].id
  transit_gateway_attachment_id  = aws_ec2_transit_gateway_vpc_attachment.vpc["partner"].id
}

# Dedicated API subnets in the existing N2 development VPC.
resource "aws_subnet" "tasks_api" {
  for_each          = local.tasks_api_subnets
  vpc_id            = data.aws_vpc.dev.id
  cidr_block        = each.value.cidr
  availability_zone = each.value.az

  tags = merge(local.common_tags, {
    Name = "N7-${each.key}"
    Tier = "tasks-api"
  })
}

resource "aws_route_table" "tasks_api" {
  for_each = aws_subnet.tasks_api
  vpc_id   = data.aws_vpc.dev.id

  tags = merge(local.common_tags, {
    Name = "N7-${each.key}-route-table"
  })
}

resource "aws_route_table_association" "tasks_api" {
  for_each       = aws_subnet.tasks_api
  subnet_id      = each.value.id
  route_table_id = aws_route_table.tasks_api[each.key].id
}

resource "aws_route" "tasks_api_to_partner" {
  for_each               = aws_route_table.tasks_api
  route_table_id         = each.value.id
  destination_cidr_block = "10.100.0.0/16"
  transit_gateway_id     = aws_ec2_transit_gateway.hub.id
}

# SG is intended for the eventual API target. No listener port is assumed.
resource "aws_security_group" "partner_tasks_api_only" {
  name        = "N7-partner-tasks-api-only"
  description = "Partner warehouse access to the tasks-api listener only."
  vpc_id      = data.aws_vpc.dev.id

  dynamic "ingress" {
    for_each = var.tasks_api_port == null ? [] : [var.tasks_api_port]
    content {
      description = "Partner warehouse tasks-api listener"
      from_port   = ingress.value
      to_port     = ingress.value
      protocol    = "tcp"
      cidr_blocks = ["10.100.0.0/16"]
    }
  }

  tags = merge(local.common_tags, {
    Name = "N7-partner-tasks-api-only"
  })
}

# Shared private DNS zone, owned by the shared-services VPC.
resource "aws_route53_zone" "private" {
  name = var.private_zone_name

  vpc {
    vpc_id = aws_vpc.additional["shared"].id
  }

  comment = "N7 private service discovery zone"

  tags = local.common_tags
}

resource "aws_route53_zone_association" "other_vpcs" {
  for_each = {
    dev     = data.aws_vpc.dev.id
    prod    = aws_vpc.additional["prod"].id
    partner = aws_vpc.additional["partner"].id
  }

  zone_id = aws_route53_zone.private.zone_id
  vpc_id  = each.value
}

resource "aws_route53_record" "tasks_api" {
  count   = var.tasks_api_private_endpoint == null ? 0 : 1
  zone_id = aws_route53_zone.private.zone_id
  name    = "tasks-api"
  type    = "CNAME"
  ttl     = 60
  records = [var.tasks_api_private_endpoint]
}

resource "aws_route53_record" "monitoring" {
  count   = var.shared_monitoring_endpoint == null ? 0 : 1
  zone_id = aws_route53_zone.private.zone_id
  name    = "monitoring"
  type    = "CNAME"
  ttl     = 60
  records = [var.shared_monitoring_endpoint]
}

# Routes for the new VPCs. Dev workload route tables are supplied after N2 exists.
resource "aws_route" "prod_to_shared" {
  route_table_id         = aws_vpc.additional["prod"].default_route_table_id
  destination_cidr_block = "10.3.0.0/16"
  transit_gateway_id     = aws_ec2_transit_gateway.hub.id
}

resource "aws_route" "shared_to_dev" {
  route_table_id         = aws_vpc.additional["shared"].default_route_table_id
  destination_cidr_block = "10.0.0.0/16"
  transit_gateway_id     = aws_ec2_transit_gateway.hub.id
}

resource "aws_route" "shared_to_prod" {
  route_table_id         = aws_vpc.additional["shared"].default_route_table_id
  destination_cidr_block = "10.2.0.0/16"
  transit_gateway_id     = aws_ec2_transit_gateway.hub.id
}

resource "aws_route" "partner_to_api" {
  for_each = local.tasks_api_subnets

  route_table_id         = aws_vpc.additional["partner"].default_route_table_id
  destination_cidr_block = each.value.cidr
  transit_gateway_id     = aws_ec2_transit_gateway.hub.id
}

resource "aws_route" "dev_workload_to_shared" {
  for_each = toset(var.dev_route_table_ids)

  route_table_id         = each.value
  destination_cidr_block = "10.3.0.0/16"
  transit_gateway_id     = aws_ec2_transit_gateway.hub.id
}
