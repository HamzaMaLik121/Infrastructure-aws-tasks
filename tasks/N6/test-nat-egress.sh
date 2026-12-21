#!/usr/bin/env bash
set -euo pipefail
cd "$(dirname "$0")"

REGION="${AWS_REGION:-ap-south-1}"
INSTANCE_ID="${1:?Usage: ./test-nat-egress.sh PRIVATE_APP_INSTANCE_ID}"
mkdir -p evidence

CMD=$(aws ssm send-command \
  --region "$REGION" \
  --instance-ids "$INSTANCE_ID" \
  --document-name AWS-RunShellScript \
  --parameters '{"commands":["curl -4 --connect-timeout 10 -fsS https://checkip.amazonaws.com"]}' \
  --query Command.CommandId \
  --output text)

aws ssm wait command-executed \
  --region "$REGION" \
  --command-id "$CMD" \
  --instance-id "$INSTANCE_ID"

aws ssm get-command-invocation \
  --region "$REGION" \
  --command-id "$CMD" \
  --instance-id "$INSTANCE_ID" \
  --output json | tee "evidence/nat-egress-${INSTANCE_ID}.json"

python3 - "$INSTANCE_ID" <<'PY'
import json, sys
path = f"evidence/nat-egress-{sys.argv[1]}.json"
data = json.load(open(path))
print("SSM status:", data.get("Status"))
print("IPv4 egress result:", data.get("StandardOutputContent", "").strip())
if data.get("Status") != "Success" or not data.get("StandardOutputContent", "").strip():
    raise SystemExit("FAIL: NAT egress test did not complete successfully.")
print("PASS: Private instance reached the IPv4 internet.")
PY
