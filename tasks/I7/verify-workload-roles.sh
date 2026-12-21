#!/usr/bin/env bash
set -euo pipefail
cd "$(dirname "$0")"
REGION="${AWS_REGION:-ap-south-1}"
mkdir -p evidence
echo "===== I3 policy simulator regression ====="
(
  cd ../I3
  ./test-access.sh
) | tee evidence/workload-role-policy-regression.txt
echo "===== I3 EC2 / SSM inventory ====="
aws ec2 describe-instances --region "$REGION" \
  --filters "Name=tag:Task,Values=I3" "Name=instance-state-name,Values=running" \
  --query 'Reservations[].Instances[].[InstanceId,IamInstanceProfile.Arn,PrivateIpAddress,State.Name]' \
  --output table | tee evidence/workload-role-instance-inventory.txt
aws ssm describe-instance-information --region "$REGION" \
  --query 'InstanceInformationList[].[InstanceId,PingStatus,PlatformName]' \
  --output table | tee evidence/workload-role-ssm-status.txt
