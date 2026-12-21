#!/usr/bin/env bash
set -euo pipefail
: "${LISTENER_ARN:?Set LISTENER_ARN}"
: "${STABLE_TG_ARN:?Set STABLE_TG_ARN}"
aws elbv2 modify-listener --listener-arn "$LISTENER_ARN" --default-actions "Type=forward,ForwardConfig={TargetGroups=[{TargetGroupArn=$STABLE_TG_ARN,Weight=100}]}"
echo "Rollback sent: listener now routes 100% to stable target group. Verify listener and target health."
