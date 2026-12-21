#!/usr/bin/env bash
set -euo pipefail
cd "$(dirname "$0")"
if [[ ! -s assignment-public-key.asc ]]; then
  echo "ERROR: assignment-public-key.asc is empty. Do not run the login-profile resource until a valid PGP public key is provided."
  exit 2
fi
terraform init
terraform fmt -check -recursive
terraform validate
terraform plan -out=tfplan
echo "Review tfplan. No automatic apply."
