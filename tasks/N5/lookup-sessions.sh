#!/usr/bin/env bash
set -euo pipefail
REGION="${AWS_REGION:-ap-south-1}"
mkdir -p evidence
aws cloudtrail lookup-events --region "$REGION" \
  --lookup-attributes AttributeKey=EventName,AttributeValue=StartSession \
  --max-results 50 --output json > evidence/ssm-start-session-events.json
python3 - <<'PYCODE'
import json
events=json.load(open('evidence/ssm-start-session-events.json')).get('Events', [])
for event in events:
    print(event.get('EventTime'), event.get('Username'), event.get('EventId'))
print(f"StartSession CloudTrail events: {len(events)}")
PYCODE
