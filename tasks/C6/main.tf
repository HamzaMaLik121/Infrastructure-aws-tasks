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

module "platform" {
  providers = {
    aws        = aws
    aws.global = aws.global
  }
  source          = "../../modules/rahbar-platform"
  name            = "bootcamp-c6"
  project         = var.project
  owner           = var.owner
  environment     = var.environment
  enable_database = false
  db_password     = null
  stable_desired  = 2
  canary_desired  = 1
  canary_weight   = 10
}
