#!/usr/bin/env bash
set -euo pipefail
cd "$(dirname "$0")"
echo "WARNING: I2 removes task-managed IAM groups, policies and users."
echo "It must not delete the existing assignment user."
terraform init
terraform plan -destroy -out=destroy.tfplan
terraform show destroy.tfplan
read -r -p "Type DESTROY-I2 to destroy only resources tracked in this I2 state: " confirm
[[ "$confirm" == "DESTROY-I2" ]] || { echo "Cancelled."; exit 1; }
terraform apply destroy.tfplan
