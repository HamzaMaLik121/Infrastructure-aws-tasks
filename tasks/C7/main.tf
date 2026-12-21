# =============================================================================
# Task C7 — Canary deployment with health-based rollback
# What this task does:
# Routes 90% of traffic to the stable target group and 10% to the canary. A broken canary simulates
# errors; a CloudWatch alarm triggers the rollback Lambda to send all traffic back to stable.
# Status: not applied yet. Uses modules/rahbar-platform.
# Build: ./build.sh makes a PLAN only (no apply). Review it, then apply by hand.
# Evidence: save command output and screenshots in evidence/ after apply.
# =============================================================================

module "platform" {
  providers = {
    aws        = aws
    aws.global = aws.global
  }
  source               = "../../modules/rahbar-platform"
  name                 = "bootcamp-c7"
  project              = var.project
  owner                = var.owner
  environment          = var.environment
  enable_database      = false
  db_password          = null
  stable_desired       = 2
  canary_desired       = 1
  canary_weight        = 10
  enable_auto_rollback = true
  simulate_bad_canary  = true
}
