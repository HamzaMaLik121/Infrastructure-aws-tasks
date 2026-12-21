# =============================================================================
# Task C9 — Availability Zone impairment game day
# What this task does:
# Runs 3 stable instances across 3 AZs behind the ALB. The runbook removes one impaired AZ from the
# ASG, raises capacity in the other AZs, checks health, then restores balance.
# Status: not applied yet. Uses modules/rahbar-platform.
# Build: ./build.sh makes a PLAN only (no apply). Review it, then apply by hand.
# Evidence: save command output and screenshots in evidence/ after apply.
# =============================================================================

module "platform" {
  providers = {
    aws        = aws
    aws.global = aws.global
  }
  source          = "../../modules/rahbar-platform"
  name            = "bootcamp-c9"
  project         = var.project
  owner           = var.owner
  environment     = var.environment
  enable_database = false
  db_password     = null
  stable_desired  = 3
  canary_desired  = 1
  canary_weight   = 10
}
