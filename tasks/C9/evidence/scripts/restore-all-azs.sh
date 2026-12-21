#!/usr/bin/env bash
set -euo pipefail
: "${ASG_NAME:?Set ASG_NAME}"
: "${ORIGINAL_SUBNETS:?Set ORIGINAL_SUBNETS to the comma-separated VPC subnet IDs saved before impairment}"
aws autoscaling update-auto-scaling-group --auto-scaling-group-name "$ASG_NAME" --vpc-zone-identifier "$ORIGINAL_SUBNETS"
aws autoscaling set-desired-capacity --auto-scaling-group-name "$ASG_NAME" --desired-capacity 3 --honor-cooldown
aws autoscaling describe-auto-scaling-groups --auto-scaling-group-names "$ASG_NAME" --output table
