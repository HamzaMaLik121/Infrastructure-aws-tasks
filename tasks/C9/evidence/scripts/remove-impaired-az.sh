#!/usr/bin/env bash
set -euo pipefail
: "${ASG_NAME:?Set ASG_NAME}"
: "${IMPAIRED_AZ:?Set IMPAIRED_AZ}"
subnets="$(aws autoscaling describe-auto-scaling-groups --auto-scaling-group-names "$ASG_NAME" --query 'AutoScalingGroups[0].VPCZoneIdentifier' --output text)"
healthy_subnets=()
for subnet in ${subnets//,/ }; do
  az="$(aws ec2 describe-subnets --subnet-ids "$subnet" --query 'Subnets[0].AvailabilityZone' --output text)"
  [[ "$az" == "$IMPAIRED_AZ" ]] || healthy_subnets+=("$subnet")
done
(( ${#healthy_subnets[@]} >= 2 )) || { echo 'Refusing: fewer than two healthy AZ subnets remain.'; exit 1; }
joined="$(IFS=,; echo "${healthy_subnets[*]}")"
aws autoscaling update-auto-scaling-group --auto-scaling-group-name "$ASG_NAME" --vpc-zone-identifier "$joined"
aws autoscaling set-desired-capacity --auto-scaling-group-name "$ASG_NAME" --desired-capacity 3 --honor-cooldown
aws autoscaling describe-auto-scaling-groups --auto-scaling-group-names "$ASG_NAME" --output table
echo 'Verify target health and customer error rate before declaring recovery.'
