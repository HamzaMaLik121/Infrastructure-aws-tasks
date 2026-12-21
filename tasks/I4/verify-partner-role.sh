#!/usr/bin/env bash
set -euo pipefail
ROLE_ARN="${1:?Usage: ./verify-partner-role.sh ROLE_ARN EXTERNAL_ID}"
EXTERNAL_ID="${2:?Provide agreed external ID}"
SESSION=$(aws sts assume-role --role-arn "$ROLE_ARN" --role-session-name I4-partner-verification --external-id "$EXTERNAL_ID" --output json)
export AWS_ACCESS_KEY_ID="$(python3 -c 'import json,sys;print(json.load(sys.stdin)["Credentials"]["AccessKeyId"])' <<< "$SESSION")"
export AWS_SECRET_ACCESS_KEY="$(python3 -c 'import json,sys;print(json.load(sys.stdin)["Credentials"]["SecretAccessKey"])' <<< "$SESSION")"
export AWS_SESSION_TOKEN="$(python3 -c 'import json,sys;print(json.load(sys.stdin)["Credentials"]["SessionToken"])' <<< "$SESSION")"
unset SESSION
aws sts get-caller-identity
aws ec2 describe-instances --max-results 5 --output table
aws cloudwatch list-metrics --max-items 5 --output table
if aws s3api list-buckets >/dev/null 2>&1; then
  echo "FAIL: vendor unexpectedly listed S3 buckets."
  exit 1
else
  echo "PASS: vendor cannot list S3 buckets."
fi
unset AWS_ACCESS_KEY_ID AWS_SECRET_ACCESS_KEY AWS_SESSION_TOKEN
