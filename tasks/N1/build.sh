#!/usr/bin/env bash
set -euo pipefail
cd "$(dirname "$0")"

mkdir -p evidence
python3 check-overlap.py | tee evidence/cidr-overlap-check.txt

echo
echo "Complete network inventory:"
cat network-plan.csv

echo
echo "Mumbai dev subnet plan:"
cat subnet-plan.csv
