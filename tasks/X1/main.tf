# =============================================================================
# Task X1 — Rahbar integrated go-live design
# What this task does:
# The capstone: one stack with the 3-AZ VPC, NAT, private app in an ASG, RDS Multi-AZ, ALB with HTTPS,
# Global Accelerator, and canary with auto rollback. It joins the IAM, network and compute tracks in
# one place.
# Status: not applied yet. Needs TF_VAR_db_password and an ACM certificate ARN.
# Build: ./build.sh makes a PLAN only (no apply). Review it, then apply by hand.
# Evidence: save command output and screenshots in evidence/ after apply.
# =============================================================================

module "platform" {
  providers = {
    aws        = aws
    aws.global = aws.global
  }
  source                    = "../../modules/rahbar-platform"
  name                      = "bootcamp-x1-capstone"
  project                   = var.project
  owner                     = var.owner
  environment               = var.environment
  enable_database           = true
  db_password               = var.db_password
  certificate_arn           = var.certificate_arn
  stable_desired            = 2
  canary_desired            = 1
  canary_weight             = 10
  enable_auto_rollback      = true
  enable_global_accelerator = true
}
