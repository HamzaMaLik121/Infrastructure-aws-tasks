#!/usr/bin/env bash
set -euo pipefail
REGION="${AWS_REGION:-ap-south-1}"
: "${PUBLIC_SUBNET_IDS:?Set PUBLIC_SUBNET_IDS to comma-separated ALB public subnet IDs}"
mkdir -p evidence
aws ec2 describe-vpc-block-public-access-options --region "$REGION" --output json > evidence/vpc-bpa-before.json
aws ec2 describe-vpc-block-public-access-exclusions --region "$REGION" --output json > evidence/vpc-bpa-exclusions-before.json
read -r -p "Type PREPARE-BPA-EXCLUSIONS-$REGION after instructor approval: " prep
[[ "$prep" == "PREPARE-BPA-EXCLUSIONS-$REGION" ]] || { echo Cancelled; exit 1; }
IFS=',' read -r -a SUBNETS <<< "$PUBLIC_SUBNET_IDS"
: > evidence/vpc-bpa-created-exclusion-ids.txt
for subnet in "${SUBNETS[@]}"; do
  subnet="$(echo "$subnet" | xargs)"
  [[ -n "$subnet" ]] || continue
  id=$(aws ec2 create-vpc-block-public-access-exclusion --region "$REGION" --subnet-id "$subnet" --internet-gateway-exclusion-mode allow-bidirectional --query 'VpcBlockPublicAccessExclusion.ExclusionId' --output text)
  echo "$id" | tee -a evidence/vpc-bpa-created-exclusion-ids.txt
done
echo "Created ALB subnet exclusions. Wait until all show create-complete:"
aws ec2 describe-vpc-block-public-access-exclusions --region "$REGION" --output table
echo "This changes inbound internet access for every VPC in $REGION."
read -r -p "Type ENABLE-INGRESS-BLOCK-$REGION after confirming exclusions are Active: " answer
[[ "$answer" == "ENABLE-INGRESS-BLOCK-$REGION" ]] || { echo "Exclusions were created but BPA was not enabled. Keep IDs for cleanup."; exit 1; }
aws ec2 modify-vpc-block-public-access-options --region "$REGION" --internet-gateway-block-mode block-ingress --output json | tee evidence/vpc-bpa-after.json
