#!/usr/bin/env bash
set -euo pipefail
cd "$(dirname "$0")"
echo "WARNING: I1 includes account-global security controls and an assignment IAM identity."
terraform init
terraform plan -destroy -out=destroy.tfplan
terraform show destroy.tfplan
read -r -p "Type DESTROY-I1 to destroy only resources tracked in this I1 state: " confirm
[[ "$confirm" == "DESTROY-I1" ]] || { echo "Cancelled."; exit 1; }
terraform apply destroy.tfplan
