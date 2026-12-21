#!/usr/bin/env bash
set -euo pipefail
cd "$(dirname "$0")"
echo "I8 does not create broken IAM fixtures. Use the instructor-provided sandbox."
echo "Reproduce one symptom, run ./diagnose.sh PRINCIPAL_ARN ACTION RESOURCE, then document the least-privilege fix."
