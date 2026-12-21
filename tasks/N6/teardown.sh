#!/usr/bin/env bash
set -euo pipefail
cd "$(dirname "$0")"
echo "First restore the exact regional VPC BPA setting:"
echo "  AWS_REGION=ap-south-1 ./restore-bpa.sh"
echo "Then remove only this task's IAM developer guardrail:"
terraform init
terraform plan -destroy -out=destroy.tfplan
terraform show destroy.tfplan
read -r -p "Type DESTROY-N6 to remove the Terraform-managed guardrail: " answer
[[ "$answer" == "DESTROY-N6" ]] || { echo Cancelled; exit 1; }
terraform apply destroy.tfplan
