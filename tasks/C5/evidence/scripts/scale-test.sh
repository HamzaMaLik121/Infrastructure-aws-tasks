#!/usr/bin/env bash
set -euo pipefail
: "${ASG_NAME:?Set ASG_NAME}"
aws autoscaling describe-auto-scaling-groups --auto-scaling-group-names "$ASG_NAME" --query 'AutoScalingGroups[0].{Desired:DesiredCapacity,Min:MinSize,Max:MaxSize,AZs:AvailabilityZones[*].ZoneName}' --output table
