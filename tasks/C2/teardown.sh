#!/usr/bin/env bash
set -euo pipefail
cd "$(dirname "$0")"
[[ -f terraform.tfstate ]] || { echo "No local state file found; refusing to guess what to destroy."; exit 1; }
terraform init
terraform plan -destroy -out=destroy.tfplan
terraform show destroy.tfplan
read -r -p "Type DESTROY-C2 to destroy only this task's state: " answer
[[ "$answer" == "DESTROY-C2" ]] || { echo "Teardown cancelled."; exit 1; }
terraform apply destroy.tfplan
