# =============================================================================
# Task C9 — Availability Zone impairment game day
# What this task does:
# Runs 3 stable instances across 3 AZs behind the ALB. The runbook removes one impaired AZ from the
# ASG, raises capacity in the other AZs, checks health, then restores balance.
# Status: not applied yet. Uses modules/rahbar-platform.
# Build: ./build.sh makes a PLAN only (no apply). Review it, then apply by hand.
# Evidence: save command output and screenshots in evidence/ after apply.
# =============================================================================

data "aws_vpc" "shared" {
  filter {
    name   = "tag:Name"
    values = ["N2-mumbai-dev"]
  }
}

module "platform" {
  providers = {
    aws        = aws
    aws.global = aws.global
  }
  source                  = "../../modules/rahbar-platform"
  shared_vpc_id           = data.aws_vpc.shared.id
  shared_subnet_base_cidr = "10.0.192.0/20"
  name                    = "bootcamp-c9"
  project                 = var.project
  owner                   = var.owner
  environment             = var.environment
  enable_database         = false
  db_password             = null
  stable_desired          = 1
  canary_desired          = 0
  canary_weight           = 0
  instance_type           = "t3.micro"
}
