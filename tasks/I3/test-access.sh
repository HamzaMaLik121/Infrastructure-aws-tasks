#!/usr/bin/env bash
set -euo pipefail

cd "$(dirname "$0")"

ACCOUNT_ID=$(aws sts get-caller-identity --query Account --output text)
BUCKET=$(terraform output -raw bucket_name)

mkdir -p evidence
OUT="evidence/access-matrix.txt"

ROLES=(
  "notes-api:arn:aws:iam::${ACCOUNT_ID}:role/I3-notes-api"
  "tasks-api:arn:aws:iam::${ACCOUNT_ID}:role/I3-tasks-api"
  "nightly-reconciliation:arn:aws:iam::${ACCOUNT_ID}:role/I3-nightly-reconciliation"
)

check() {
  local workload="$1"
  local role="$2"
  local action="$3"
  local resource="$4"
  local expected="$5"

  actual=$(aws iam simulate-principal-policy \
    --policy-source-arn "$role" \
    --action-names "$action" \
    --resource-arns "$resource" \
    --query 'EvaluationResults[0].EvalDecision' \
    --output text)

  printf "%-25s %-15s %-12s expected=%-8s actual=%s\n" \
    "$workload" "$action" "$resource" "$expected" "$actual" \
    | tee -a "$OUT"

  if [[ "$expected" == "allowed" && "$actual" != "allowed" ]]; then
    echo "FAILED"
    exit 1
  fi

  if [[ "$expected" == "denied" && "$actual" != "implicitDeny" && "$actual" != "explicitDeny" ]]; then
    echo "FAILED"
    exit 1
  fi
}

echo "I3 IAM ACCESS MATRIX" > "$OUT"

for ENTRY in "${ROLES[@]}"; do
  WORKLOAD="${ENTRY%%:*}"
  ROLE="${ENTRY#*:}"

  for PREFIX in photos pod reports; do
    GET_EXPECTED="denied"
    PUT_EXPECTED="denied"

    case "${WORKLOAD}:${PREFIX}" in
      notes-api:photos)
        GET_EXPECTED="allowed"
        PUT_EXPECTED="allowed"
        ;;
      tasks-api:pod)
        GET_EXPECTED="allowed"
        PUT_EXPECTED="allowed"
        ;;
      nightly-reconciliation:photos|nightly-reconciliation:pod)
        GET_EXPECTED="allowed"
        ;;
      nightly-reconciliation:reports)
        PUT_EXPECTED="allowed"
        ;;
    esac

    RESOURCE="arn:aws:s3:::${BUCKET}/${PREFIX}/test-object"

    check "$WORKLOAD" "$ROLE" s3:GetObject "$RESOURCE" "$GET_EXPECTED"
    check "$WORKLOAD" "$ROLE" s3:PutObject "$RESOURCE" "$PUT_EXPECTED"
  done

  check "$WORKLOAD" "$ROLE" s3:ListBucket \
    "arn:aws:s3:::${BUCKET}" denied
done

echo "PASS: All expected access decisions matched." | tee -a "$OUT"
