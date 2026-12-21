#!/usr/bin/env bash
set -euo pipefail
cd "$(dirname "$0")"
REGION="${AWS_REGION:-ap-south-1}"
LOG_GROUP="${1:?Usage: ./query-flow-logs.sh LOG_GROUP_NAME [SOURCE_IP] [DESTINATION_PORT]}"
SOURCE_IP="${2:-}"
PORT="${3:-}"
mkdir -p evidence
FILTER='fields @timestamp, srcAddr, dstAddr, srcPort, dstPort, action, interfaceId | sort @timestamp desc | limit 100'
if [[ -n "$SOURCE_IP" ]]; then
  FILTER="$FILTER | filter srcAddr = '$SOURCE_IP' or dstAddr = '$SOURCE_IP'"
fi
if [[ -n "$PORT" ]]; then
  FILTER="$FILTER | filter dstPort = $PORT or srcPort = $PORT"
fi
START=$(( $(date +%s) - 3600 ))
END=$(date +%s)
QUERY_ID=$(aws logs start-query --region "$REGION" --log-group-name "$LOG_GROUP" \
  --start-time "$START" --end-time "$END" --query-string "$FILTER" \
  --query queryId --output text)
echo "Query ID: $QUERY_ID"
for attempt in {1..12}; do
  STATUS=$(aws logs get-query-results --region "$REGION" --query-id "$QUERY_ID" --query status --output text)
  echo "Status: $STATUS"
  [[ "$STATUS" == "Complete" || "$STATUS" == "Failed" || "$STATUS" == "Cancelled" ]] && break
  sleep 5
done
aws logs get-query-results --region "$REGION" --query-id "$QUERY_ID" --output json \
  | tee "evidence/flow-query-${QUERY_ID}.json"
