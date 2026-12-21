# =============================================================================
# Task N4 — Filtering traffic between tiers
# What this task does:
# Adds 3 security groups (ALB, app, DB), a tier NACL that denies the blocked CIDR 203.0.113.0/24 and
# unwanted traffic, and VPC Flow Logs to CloudWatch. We then test the reachability matrix.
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
data "aws_subnets" "public" {
  filter {
    name   = "vpc-id"
    values = [data.aws_vpc.dev.id]
  }
  filter {
    name   = "tag:Tier"
    values = ["public"]
  }
}
data "aws_subnets" "app" {
  filter {
    name   = "vpc-id"
    values = [data.aws_vpc.dev.id]
  }
  filter {
    name   = "tag:Tier"
    values = ["app"]
  }
}
data "aws_subnets" "database" {
  filter {
    name   = "vpc-id"
    values = [data.aws_vpc.dev.id]
  }
  filter {
    name   = "tag:Tier"
    values = ["database"]
  }
}
locals {
  subnet_tiers = {
    public   = data.aws_subnets.public.ids
    app      = data.aws_subnets.app.ids
    database = data.aws_subnets.database.ids
  }
}
resource "aws_security_group" "alb" {
  name        = "N4-alb-sg"
  description = "Public HTTP/S ingress; forward to app only."
  vpc_id      = data.aws_vpc.dev.id
  ingress {
    from_port   = 80
    to_port     = 80
    protocol    = "tcp"
    cidr_blocks = ["0.0.0.0/0"]
  }
  ingress {
    from_port   = 443
    to_port     = 443
    protocol    = "tcp"
    cidr_blocks = ["0.0.0.0/0"]
  }
  egress {
    from_port   = var.app_port
    to_port     = var.app_port
    protocol    = "tcp"
    cidr_blocks = ["10.0.0.0/16"]
  }
  tags = merge(local.common_tags, { Name = "N4-alb-sg" })
}
resource "aws_security_group" "app" {
  name        = "N4-app-sg"
  description = "App only from ALB; DB and SSM egress."
  vpc_id      = data.aws_vpc.dev.id
  ingress {
    from_port       = var.app_port
    to_port         = var.app_port
    protocol        = "tcp"
    security_groups = [aws_security_group.alb.id]
  }
  egress {
    from_port   = var.db_port
    to_port     = var.db_port
    protocol    = "tcp"
    cidr_blocks = ["10.0.64.0/18"]
  }
  egress {
    from_port   = 443
    to_port     = 443
    protocol    = "tcp"
    cidr_blocks = ["0.0.0.0/0"]
    description = "SSM agent outbound HTTPS via NAT"
  }
  tags = merge(local.common_tags, { Name = "N4-app-sg" })
}
resource "aws_security_group" "database" {
  name        = "N4-db-sg"
  description = "Database only from app servers; outbound limited to VPC."
  vpc_id      = data.aws_vpc.dev.id

  ingress {
    from_port       = var.db_port
    to_port         = var.db_port
    protocol        = "tcp"
    security_groups = [aws_security_group.app.id]
  }

  egress {
    from_port   = 0
    to_port     = 0
    protocol    = "-1"
    cidr_blocks = ["10.0.0.0/16"]
    description = "Database outbound traffic restricted to the VPC."
  }

  tags = merge(local.common_tags, { Name = "N4-db-sg" })
}
resource "aws_network_acl" "tier" {
  for_each   = local.subnet_tiers
  vpc_id     = data.aws_vpc.dev.id
  subnet_ids = each.value
  tags       = merge(local.common_tags, { Name = "N4-${each.key}-nacl", Tier = each.key })
}
resource "aws_network_acl_rule" "deny_attacker" {
  for_each       = aws_network_acl.tier
  network_acl_id = each.value.id
  rule_number    = 50
  egress         = false
  protocol       = "-1"
  rule_action    = "deny"
  cidr_block     = var.blocked_cidr
}
resource "aws_network_acl_rule" "allow_vpc_ingress" {
  for_each       = aws_network_acl.tier
  network_acl_id = each.value.id
  rule_number    = each.key == "public" ? 120 : 100
  egress         = false
  protocol       = "-1"
  rule_action    = "allow"
  cidr_block     = "10.0.0.0/16"
}
resource "aws_network_acl_rule" "allow_public_http" {
  network_acl_id = aws_network_acl.tier["public"].id
  rule_number    = 100
  egress         = false
  protocol       = "tcp"
  rule_action    = "allow"
  cidr_block     = "0.0.0.0/0"
  from_port      = 80
  to_port        = 80
}
resource "aws_network_acl_rule" "allow_public_https" {
  network_acl_id = aws_network_acl.tier["public"].id
  rule_number    = 101
  egress         = false
  protocol       = "tcp"
  rule_action    = "allow"
  cidr_block     = "0.0.0.0/0"
  from_port      = 443
  to_port        = 443
}
resource "aws_network_acl_rule" "allow_public_ephemeral" {
  network_acl_id = aws_network_acl.tier["public"].id
  rule_number    = 110
  egress         = false
  protocol       = "tcp"
  rule_action    = "allow"
  cidr_block     = "0.0.0.0/0"
  from_port      = 1024
  to_port        = 65535
}
resource "aws_network_acl_rule" "allow_internet_egress" {
  for_each = {
    for key, nacl in aws_network_acl.tier :
    key => nacl if key != "database"
  }
  network_acl_id = each.value.id
  rule_number    = 100
  egress         = true
  protocol       = "-1"
  rule_action    = "allow"
  cidr_block     = "0.0.0.0/0"
}

# Database tier stays isolated: no route and no NACL rule can send traffic outside the VPC.
resource "aws_network_acl_rule" "allow_database_vpc_egress" {
  network_acl_id = aws_network_acl.tier["database"].id
  rule_number    = 100
  egress         = true
  protocol       = "-1"
  rule_action    = "allow"
  cidr_block     = "10.0.0.0/16"
}
resource "aws_cloudwatch_log_group" "flow" {
  name              = "/aws/vpc/N4-flow-logs"
  retention_in_days = 14
  tags              = merge(local.common_tags, { Task = "N4" })
}
resource "aws_iam_role" "flow_logs" {
  name = "N4-VPCFlowLogsRole"
  assume_role_policy = jsonencode({
    Version = "2012-10-17"
    Statement = [{
      Effect    = "Allow"
      Principal = { Service = "vpc-flow-logs.amazonaws.com" }
      Action    = "sts:AssumeRole"
    }]
  })
}
resource "aws_iam_role_policy" "flow_logs" {
  name = "N4-VPCFlowLogsWrite"
  role = aws_iam_role.flow_logs.id
  policy = jsonencode({
    Version = "2012-10-17"
    Statement = [{
      Effect   = "Allow"
      Action   = ["logs:CreateLogStream", "logs:PutLogEvents", "logs:DescribeLogGroups", "logs:DescribeLogStreams"]
      Resource = "${aws_cloudwatch_log_group.flow.arn}:*"
    }]
  })
}
resource "aws_flow_log" "vpc" {
  vpc_id               = data.aws_vpc.dev.id
  traffic_type         = "ALL"
  log_destination_type = "cloud-watch-logs"
  log_destination      = aws_cloudwatch_log_group.flow.arn
  iam_role_arn         = aws_iam_role.flow_logs.arn
  tags                 = merge(local.common_tags, { Name = "N4-vpc-flow-logs" })
}
