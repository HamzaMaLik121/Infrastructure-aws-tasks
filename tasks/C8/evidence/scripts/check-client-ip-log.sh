#!/usr/bin/env bash
set -euo pipefail
: "${LOG_BUCKET:?Set LOG_BUCKET output from Terraform}"
aws s3 ls "s3://${LOG_BUCKET}/instances/" --recursive
# Download one instance log and confirm the X-Forwarded-For value is present.
key="$(aws s3api list-objects-v2 --bucket "$LOG_BUCKET" --prefix instances/ --query 'Contents[0].Key' --output text)"
[[ -n "$key" && "$key" != "None" ]]
aws s3 cp "s3://${LOG_BUCKET}/${key}" - | grep -E 'client_ip=[0-9a-fA-F:.]+'
