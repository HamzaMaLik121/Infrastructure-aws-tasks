#!/usr/bin/env bash
set -euo pipefail
cd "$(dirname "$0")"
terraform init
terraform plan -destroy -out=destroy.tfplan
terraform show destroy.tfplan
read -r -p "Type DESTROY to apply this task state's destroy plan: " x
[[ "$x" == DESTROY ]] || { echo Cancelled; exit 1; }
terraform apply destroy.tfplan
