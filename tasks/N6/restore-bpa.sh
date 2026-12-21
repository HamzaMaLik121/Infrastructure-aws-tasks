#!/usr/bin/env bash
set -euo pipefail
REGION="${AWS_REGION:-ap-south-1}"
FILE="evidence/vpc-bpa-before.json"
[[ -s "$FILE" ]] || { echo "Missing snapshot $FILE; refusing to guess original setting."; exit 1; }
MODE=$(python3 -c 'import json,sys; d=json.load(open(sys.argv[1])); print(d["VpcBlockPublicAccessOptions"]["InternetGatewayBlockMode"].lower())' "$FILE")
echo "Restoring original mode: $MODE"
read -r -p "Type RESTORE-BPA-$REGION to continue: " answer
[[ "$answer" == "RESTORE-BPA-$REGION" ]] || exit 1
aws ec2 modify-vpc-block-public-access-options --region "$REGION" --internet-gateway-block-mode "$MODE" --output json | tee evidence/vpc-bpa-restored.json
if [[ -f evidence/vpc-bpa-created-exclusion-ids.txt ]]; then
  while read -r ID; do
    [[ -z "$ID" ]] || aws ec2 delete-vpc-block-public-access-exclusion --region "$REGION" --exclusion-id "$ID"
  done < evidence/vpc-bpa-created-exclusion-ids.txt
fi
aws ec2 describe-vpc-block-public-access-options --region "$REGION" --output json > evidence/vpc-bpa-verified-restored.json
