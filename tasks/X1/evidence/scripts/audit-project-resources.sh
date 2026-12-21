#!/usr/bin/env bash
set -euo pipefail
for region in ap-south-1 ap-southeast-1; do
  echo "===== Project=bootcamp resources in $region ====="
  aws resourcegroupstaggingapi get-resources \
    --region "$region" \
    --tag-filters Key=Project,Values=bootcamp \
    --query 'ResourceTagMappingList[].{ARN:ResourceARN,Tags:Tags}' \
    --output table
 done
