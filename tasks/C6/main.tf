# =============================================================================
# Task C6 — Health-gated launch and graceful drain
# What this task does:
# Uses ALB health checks and instance warmup so new instances get traffic only when healthy.
# Deregistration delay (30s) and the ASG lifecycle hook (120s) let in-flight requests finish. Shutdown
# uploads app logs to S3.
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
  shared_subnet_base_cidr = "10.0.144.0/20"
  name                    = "bootcamp-c6"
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
