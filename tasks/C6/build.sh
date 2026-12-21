#!/usr/bin/env bash
set -euo pipefail
cd "$(dirname "$0")"
echo "C6: plan-only build. No AWS changes are made by this script."
terraform fmt -recursive
if [[ -d ../../modules/rahbar-platform ]]; then terraform fmt -recursive ../../modules/rahbar-platform; fi
terraform init
terraform validate
terraform plan -out=tfplan
terraform show tfplan
cat <<'NEXT'
Plan created as ./tfplan. Review it carefully, especially billable resources.
Apply only when explicitly ready: terraform apply ./tfplan
NEXT
