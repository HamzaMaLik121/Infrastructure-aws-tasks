#!/usr/bin/env bash
# One-click apply script for the assignment.
# Applies all ready Terraform tasks in dependency order, one at a time.
# Skips live tasks (I1, I2), script-only tasks that need a partner or sandbox,
# and tasks that need extra inputs.
#
# Usage:
#   ./apply-all.sh             # apply everything that is ready
#   ./apply-all.sh --dry-run   # show what would run, change nothing
#   ./apply-all.sh --list      # show the task list and skip reasons
#
# Optional inputs (export before running to include more tasks):
#   TF_VAR_db_password=...     # includes X1
#   TF_VAR_certificate_arn=... # HTTPS for C8 and X1
#
# Logs: docs/apply-all-<timestamp>.log

set -uo pipefail

ROOT="$(cd "$(dirname "$0")" && pwd)"
cd "$ROOT"

DRY_RUN=0
LIST_ONLY=0
ALL_VPCS=0
for arg in "$@"; do
  case "$arg" in
    --dry-run) DRY_RUN=1 ;;
    --list) LIST_ONLY=1 ;;
    --all-vpcs) ALL_VPCS=1 ;;
    -h|--help) sed -n '2,18p' "$0"; exit 0 ;;
    *) echo "Unknown option: $arg" >&2; exit 2 ;;
  esac
done

STAMP="$(date +%Y%m%d-%H%M%S)"
LOG="docs/apply-all-${STAMP}.log"

# Apply order. N2 must come before N3, N4, N7, N8 (they read the N2 VPC).
# C5-C9 and X1 reuse the N2 VPC and its NAT route tables, so they add no VPC.
APPLY_ORDER=(N1 I3 N2 N7 N3 N4 N5 I5 N8 C1 C2 C3 C4 C5 C6 C7 C8 C9)
if [[ -n "${TF_VAR_db_password:-}" ]]; then
  APPLY_ORDER+=(X1)
fi

# Tasks that are skipped, with the reason.
SKIP_REASONS=(
  "I1|live state - do not re-apply"
  "I2|live users and groups - do not re-apply; MFA is manual"
  "I7|script only - offboarding already done"
  "I4|needs partner account (vendor_account_id, external_id)"
  "I6|needs instructor sandbox inputs (contractor_username, workload_bucket_arn)"
  "I8|script only - needs instructor broken fixtures"
  "N6|region-wide public access block - breaks public subnets; test and restore separately"
    "N9|script only - needs partner fault injection"
)
if [[ -z "${TF_VAR_db_password:-}" ]]; then
  SKIP_REASONS+=("X1|needs TF_VAR_db_password (set it to include X1)")
fi

print_plan() {
  echo "Tasks to apply, in order:"
  for t in "${APPLY_ORDER[@]}"; do
    if [[ "$t" == "N1" ]]; then
      echo "  $t  (script only, no AWS cost)"
    else
      echo "  $t  (terraform init + apply)"
    fi
  done
  echo
  echo "Tasks skipped:"
  for row in "${SKIP_REASONS[@]}"; do
    echo "  ${row%%|*}  - ${row#*|}"
  done
  if [[ -z "${TF_VAR_certificate_arn:-}" ]]; then
    echo
    echo "Note: TF_VAR_certificate_arn is not set. C8 and X1 will use HTTP only."
  fi
}

if [[ "$LIST_ONLY" == "1" ]]; then
  print_plan
  exit 0
fi

if ! command -v terraform >/dev/null 2>&1; then
  echo "ERROR: terraform is not installed." >&2
  exit 1
fi
if ! command -v aws >/dev/null 2>&1; then
  echo "ERROR: aws CLI is not installed." >&2
  exit 1
fi

if [[ "$DRY_RUN" == "1" ]]; then
  echo "DRY RUN - no AWS changes will be made."
  print_plan
  exit 0
fi

ACCOUNT="$(aws sts get-caller-identity --query Account --output text 2>/dev/null || true)"
if [[ -z "$ACCOUNT" ]]; then
  echo "ERROR: no AWS credentials. Run: aws sts get-caller-identity" >&2
  exit 1
fi

mkdir -p docs
exec > >(tee -a "$LOG") 2>&1

echo "Apply all started: $(date)"
echo "Account: $ACCOUNT   Log: $LOG"
print_plan
echo
echo "WARNING: this creates billable resources (NAT gateways, EC2, RDS, EKS)."
echo "Tear down cost-bearing tasks when your evidence is captured."
echo

RESULTS=()
FAILED=0

run_task() {
  local t="$1"
  local dir="tasks/$t"
  local evid="$dir/evidence"
  mkdir -p "$evid"

  if [[ "$t" == "N1" ]]; then
    echo "===== $t (script only) ====="
    if bash "$dir/build.sh"; then
      RESULTS+=("$t|OK")
    else
      RESULTS+=("$t|FAILED")
      FAILED=1
    fi
    return
  fi

  if [[ ! -f "$dir/main.tf" ]]; then
    echo "===== $t SKIPPED - no main.tf ====="
    RESULTS+=("$t|SKIPPED (no main.tf)")
    return
  fi

  echo "===== $t ====="
  (
    cd "$dir" || exit 1
    TF_IN_AUTOMATION=1 terraform init -input=false || exit 1
    if [[ -f terraform.tfvars ]]; then
      TF_IN_AUTOMATION=1 terraform apply -auto-approve -input=false -var-file=terraform.tfvars
    else
      TF_IN_AUTOMATION=1 terraform apply -auto-approve -input=false
    fi
  )
  local rc=$?
  if [[ $rc -eq 0 ]]; then
    echo "----- $t applied OK -----"
    RESULTS+=("$t|OK")
  else
    echo "----- $t FAILED (exit $rc) -----"
    RESULTS+=("$t|FAILED (exit $rc)")
    FAILED=1
  fi
}

for t in "${APPLY_ORDER[@]}"; do
  run_task "$t"
  echo
done

echo "================ SUMMARY ================"
for row in "${RESULTS[@]}"; do
  printf '%-4s %s\n' "${row%%|*}" "${row#*|}"
done
echo
echo "Skipped:"
for row in "${SKIP_REASONS[@]}"; do
  printf '%-4s %s\n' "${row%%|*}" "${row#*|}"
done
echo
echo "Full log: $LOG"
echo "Applied tasks with evidence folders: tasks/<ID>/evidence/"
echo "Tear down cost-bearing tasks when done with: cd tasks/<ID> && ./teardown.sh"
[[ "$FAILED" == "0" ]] && echo "RESULT: all ready tasks applied." || echo "RESULT: some tasks failed. Check the log above."
exit "$FAILED"
