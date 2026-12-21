#!/usr/bin/env bash
set -euo pipefail

cd "$(dirname "$0")"
REGION="${AWS_REGION:-ap-south-1}"

DB_ROUTE_TABLE_ID="${1:?Usage: ./test-egress.sh DB_ROUTE_TABLE_ID INSTANCE_ID:EXPECTED_EGRESS_IP [...]}"
shift

if [[ "$#" -ne 3 ]]; then
  echo "ERROR: Provide exactly three INSTANCE_ID:EXPECTED_EGRESS_IP pairs."
  exit 2
fi

mkdir -p evidence

echo "Checking database route table..."
aws ec2 describe-route-tables \
  --region "$REGION" \
  --route-table-ids "$DB_ROUTE_TABLE_ID" \
  --output json | tee evidence/database-route-table.json

python3 - <<'PY'
import json
data = json.load(open("evidence/database-route-table.json"))
routes = data["RouteTables"][0]["Routes"]

active_default = [
    route for route in routes
    if route.get("DestinationCidrBlock") == "0.0.0.0/0"
    and route.get("State") == "active"
]

if active_default:
    print("FAIL: Database route table has an active IPv4 default route.")
    raise SystemExit(1)

print("PASS: Database route table has no active IPv4 default route.")
PY

for pair in "$@"; do
  if [[ "$pair" != *:* ]]; then
    echo "ERROR: Invalid pair: $pair"
    exit 2
  fi

  INSTANCE_ID="${pair%%:*}"
  EXPECTED_IP="${pair#*:}"

  if [[ -z "$INSTANCE_ID" || -z "$EXPECTED_IP" || "$INSTANCE_ID" == "$EXPECTED_IP" ]]; then
    echo "ERROR: Invalid INSTANCE_ID:EXPECTED_EGRESS_IP pair: $pair"
    exit 2
  fi

  echo "Testing instance $INSTANCE_ID..."

  CMD_ID=$(
    aws ssm send-command \
      --region "$REGION" \
      --instance-ids "$INSTANCE_ID" \
      --document-name AWS-RunShellScript \
      --parameters '{"commands":["set -e","curl -4 --connect-timeout 10 -fsS https://checkip.amazonaws.com"]}' \
      --query 'Command.CommandId' \
      --output text
  )

  aws ssm wait command-executed \
    --region "$REGION" \
    --command-id "$CMD_ID" \
    --instance-id "$INSTANCE_ID"

  OUTPUT="evidence/egress-${INSTANCE_ID}.json"

  aws ssm get-command-invocation \
    --region "$REGION" \
    --command-id "$CMD_ID" \
    --instance-id "$INSTANCE_ID" \
    --output json > "$OUTPUT"

  STATUS=$(python3 -c 'import json,sys; print(json.load(open(sys.argv[1])).get("Status","Unknown"))' "$OUTPUT")
  ACTUAL_IP=$(python3 -c 'import json,sys; print(json.load(open(sys.argv[1])).get("StandardOutputContent","").strip())' "$OUTPUT")

  echo "$INSTANCE_ID status=$STATUS expected=$EXPECTED_IP actual=$ACTUAL_IP"

  if [[ "$STATUS" != "Success" ]]; then
    echo "FAIL: SSM command did not succeed."
    exit 1
  fi

  if [[ "$ACTUAL_IP" != "$EXPECTED_IP" ]]; then
    echo "FAIL: Egress IP mismatch."
    exit 1
  fi

  echo "PASS: $INSTANCE_ID uses the expected egress IP."
done

echo "PASS: All three app instances returned their expected egress IP."
echo "PASS: Database route table has no active IPv4 default route."
