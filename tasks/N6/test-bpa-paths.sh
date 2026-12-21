#!/usr/bin/env bash
set -euo pipefail
cd "$(dirname "$0")"

TEST_IP="${1:?Usage: ./test-bpa-paths.sh TEST_PUBLIC_IP ALB_URL before|after}"
ALB_URL="${2:?Provide the public ALB URL}"
PHASE="${3:?Specify before or after}"

[[ "$PHASE" == "before" || "$PHASE" == "after" ]] || {
  echo "Phase must be before or after."
  exit 1
}

mkdir -p evidence
REPORT="evidence/bpa-paths-${PHASE}.txt"

{
  echo "N6 BPA path test: $PHASE"
  echo "Timestamp: $(date -u)"
  echo "Test instance: http://$TEST_IP:8080"

  if curl --connect-timeout 5 --max-time 8 -fsS "http://$TEST_IP:8080" >/dev/null; then
    INSTANCE="REACHABLE"
  else
    INSTANCE="NOT_REACHABLE"
  fi
  echo "Test instance result: $INSTANCE"

  echo "Public ALB: $ALB_URL"
  if curl --connect-timeout 10 --max-time 15 -fsS -o /dev/null "$ALB_URL"; then
    echo "ALB result: REACHABLE"
    ALB="PASS"
  else
    echo "ALB result: NOT_REACHABLE"
    ALB="FAIL"
  fi

  if [[ "$PHASE" == "before" && "$INSTANCE" != "REACHABLE" ]]; then
    echo "FAIL: Test instance should be reachable before BPA."
    exit 1
  fi
  if [[ "$PHASE" == "after" && "$INSTANCE" != "NOT_REACHABLE" ]]; then
    echo "FAIL: Test instance should be blocked after BPA."
    exit 1
  fi
  [[ "$ALB" == "PASS" ]] || exit 1

  echo "PASS: Expected test-instance and ALB paths verified."
} 2>&1 | tee "$REPORT"
