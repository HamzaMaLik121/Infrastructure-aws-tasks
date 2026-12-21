#!/usr/bin/env bash
set -euo pipefail
cd "$(dirname "$0")"
terraform init
terraform fmt -recursive
terraform validate
terraform plan -out=tfplan
printf '
Review tfplan carefully. Apply only after confirming the assignment user and all names.
'
printf 'Then run: terraform apply tfplan
'
