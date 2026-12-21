#!/usr/bin/env bash
set -euo pipefail
cd "$(dirname "$0")"
terraform init
terraform fmt -recursive
terraform validate
terraform plan -out=tfplan
echo "Plan created only. Review with: terraform show tfplan"
echo "Apply manually only after review: terraform apply tfplan"
