# =============================================================================
# Task N6 — A guarantee against public exposure
# What this task does:
# Uses region-level VPC Block Public Access (BPA) so VPC resources cannot get public internet paths.
# The test fixture (open SG + instance) proves direct public access fails while an allowed ALB entry
# still works. BPA is changed only by the guarded snapshot/enable/restore scripts in this folder.
# Status: not applied yet. Needs N2 applied first. Restore BPA to default-state/off after the test.
# Build: ./build.sh makes a PLAN only (no apply). Review it, then apply by hand.
# Evidence: save command output and screenshots in evidence/ after apply.
# =============================================================================

# VPC Block Public Access is a regional account-level control.
# It is intentionally managed through the guarded snapshot/enable/restore scripts.
