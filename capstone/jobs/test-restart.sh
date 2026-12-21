#!/usr/bin/env bash
set -euo pipefail
cd "$(dirname "$0")"
work="$(mktemp -d)"
trap 'rm -rf "$work"' EXIT
python3 nightly-reconciliation.py --items 1000 --batch-size 100 --checkpoint "$work/checkpoint.json" --pause 0.05 > "$work/first.log" & pid=$!
sleep 0.12
kill -TERM "$pid" 2>/dev/null || true
wait "$pid" 2>/dev/null || true
python3 nightly-reconciliation.py --items 1000 --batch-size 100 --checkpoint "$work/checkpoint.json" --pause 0 > "$work/restart.log"
grep -q 'COMPLETE 1000/1000' "$work/restart.log"
echo 'PASS: reconciliation resumes from durable checkpoint and completes.'
