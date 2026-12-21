#!/usr/bin/env bash
set -euo pipefail
cd "$(dirname "$0")"
echo "WARNING: I3 includes an S3 bucket, IAM roles and EC2 instances."
terraform init
terraform plan -destroy -out=destroy.tfplan
terraform show destroy.tfplan
read -r -p "Type DESTROY-I3 to destroy only the resources in this I3 state: " answer
[[ "$answer" == "DESTROY-I3" ]] || { echo "Cancelled."; exit 1; }
terraform apply destroy.tfplan
