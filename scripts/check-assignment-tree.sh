#!/usr/bin/env bash
set -euo pipefail
ROOT="$(cd "$(dirname "$0")/.." && pwd)"
TASKS=(I1 I2 I3 I4 I5 I6 I7 I8 N1 N2 N3 N4 N5 N6 N7 N8 N9 C1 C2 C3 C4 C5 C6 C7 C8 C9 X1)
for task in "${TASKS[@]}"; do
  dir="$ROOT/tasks/$task"
  [[ -d "$dir" ]] || { echo "MISSING task directory: $task"; exit 1; }
  for file in task-brief.md design.md diagram.mmd build.sh teardown.sh evidence/README.md evidence/acceptance-checklist.md; do
    [[ -s "$dir/$file" ]] || { echo "MISSING/EMPTY: tasks/$task/$file"; exit 1; }
  done
done
for module in iam vpc ec2 autoscaling alb backup rahbar-platform; do
  [[ -s "$ROOT/modules/$module/README.md" ]] || { echo "MISSING module README: $module"; exit 1; }
done
echo "PASS: all 27 official task folders and 7 module documentation files exist."
echo "Note: I7, I8, N1 and N9 are operational/design tasks and intentionally have no Terraform root."
