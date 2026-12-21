# =============================================================================
# Task C8 — TLS ingress, stable addresses and canary traffic
# What this task does:
# Adds an ACM certificate, an HTTPS listener with TLS 1.3 policy, HTTP-to-HTTPS redirect, Global
# Accelerator static addresses, and weighted 90/10 canary traffic.
# Status: not applied yet. Needs an ACM certificate ARN in ap-south-1.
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
  source                    = "../../modules/rahbar-platform"
  shared_vpc_id             = data.aws_vpc.shared.id
  shared_subnet_base_cidr   = "10.0.176.0/20"
  name                      = "bootcamp-c8"
  project                   = var.project
  owner                     = var.owner
  environment               = var.environment
  enable_database           = false
  db_password               = null
  stable_desired            = 1
  canary_desired            = 1
  canary_weight             = 10
  instance_type             = "t3.micro"
  certificate_arn           = var.certificate_arn
  enable_global_accelerator = false
}
