#!/usr/bin/env bash
set -euo pipefail

REGION="${AWS_REGION:-ap-south-1}"
INSTANCE_ID="${1:?Usage: ./test-ipv6.sh APP_INSTANCE_ID}"

mkdir -p "$(dirname "$0")/evidence"
OUT="$(dirname "$0")/evidence/ipv6-egress-${INSTANCE_ID}.json"

COMMAND_ID=$(
  aws ssm send-command \
    --region "$REGION" \
    --instance-ids "$INSTANCE_ID" \
    --document-name AWS-RunShellScript \
    --parameters '{"commands":["set -e","echo TEST=IPv6_EGRESS","curl -6 --connect-timeout 10 -fsS https://api64.ipify.org","echo","echo RESULT=SUCCESS"]}' \
    --query 'Command.CommandId' \
    --output text
)

echo "SSM command: $COMMAND_ID"

aws ssm wait command-executed \
  --region "$REGION" \
  --command-id "$COMMAND_ID" \
  --instance-id "$INSTANCE_ID"

aws ssm get-command-invocation \
  --region "$REGION" \
  --command-id "$COMMAND_ID" \
  --instance-id "$INSTANCE_ID" \
  --output json | tee "$OUT"

STATUS=$(python3 -c 'import json,sys; print(json.load(open(sys.argv[1])).get("Status","Unknown"))' "$OUT")

if [[ "$STATUS" != "Success" ]]; then
  echo "FAIL: IPv6 egress test did not succeed. Status=$STATUS"
  exit 1
fi

echo "PASS: Instance completed the IPv6-only external connectivity test."
