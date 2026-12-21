#!/usr/bin/env bash
set -euo pipefail
: "${INSTANCE_ID:?Set INSTANCE_ID}"
: "${TARGET_GROUP_ARN:?Set TARGET_GROUP_ARN}"
launch="$(aws ec2 describe-instances --instance-ids "$INSTANCE_ID" --query 'Reservations[0].Instances[0].LaunchTime' --output text)"
start="$(python3 -c 'import datetime,sys; print(int(datetime.datetime.fromisoformat(sys.argv[1].replace("Z","+00:00")).timestamp()))' "$launch")"
for _ in $(seq 1 180); do
  state="$(aws elbv2 describe-target-health --target-group-arn "$TARGET_GROUP_ARN" --targets Id="$INSTANCE_ID" --query 'TargetHealthDescriptions[0].TargetHealth.State' --output text 2>/dev/null || true)"
  if [[ "$state" == "healthy" ]]; then
    now="$(date +%s)"
    echo "instance=$INSTANCE_ID launch_time=$launch healthy_epoch=$now boot_to_healthy_seconds=$((now-start))"
    exit 0
  fi
  sleep 5
done
echo "Instance did not become healthy within 15 minutes: $INSTANCE_ID" >&2
exit 1
