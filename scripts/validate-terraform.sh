#!/usr/bin/env bash
set -euo pipefail
ROOT="$(cd "$(dirname "$0")/.." && pwd)"
command -v terraform >/dev/null 2>&1 || { echo "Terraform CLI is required."; exit 127; }
TASK_ROOTS=(I1 I2 I3 I4 I5 I6 N2 N3 N4 N5 N6 N7 N8 C1 C2 C3 C4 C5 C6 C7 C8 C9 X1)
MODULES=(iam vpc ec2 autoscaling alb backup)
for task in "${TASK_ROOTS[@]}"; do
  echo "===== tasks/$task ====="
  (
    cd "$ROOT/tasks/$task"
    terraform fmt -recursive
    terraform init -backend=false -input=false
    terraform validate
  )
done
for module in "${MODULES[@]}"; do
  echo "===== modules/$module ====="
  (
    cd "$ROOT/modules/$module"
    terraform fmt -recursive
    terraform init -backend=false -input=false
    terraform validate
  )
done
echo "PASS: all implemented Terraform task roots and reusable modules formatted and validated."
echo "This script does not plan, apply, destroy or modify AWS resources."
