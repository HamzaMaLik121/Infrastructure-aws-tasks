#!/usr/bin/env bash
set -euo pipefail
: "${INSTANCE_ID:?Set INSTANCE_ID to the temporary SSM-managed fio host}"
: "${VOLUME_ID:?Set VOLUME_ID to the attached gp3 test volume}"
command_id="$(aws ssm send-command \
  --instance-ids "$INSTANCE_ID" \
  --document-name AWS-RunShellScript \
  --parameters commands='["/usr/local/bin/run-ebs-benchmark"]' \
  --comment 'C3 fio load during online EBS modification' \
  --query 'Command.CommandId' --output text)"
echo "fio command started: $command_id"
aws ec2 modify-volume --volume-id "$VOLUME_ID" --iops 12000 --throughput 500
aws ec2 wait volume-modified --volume-ids "$VOLUME_ID"
aws ec2 describe-volumes-modifications --volume-ids "$VOLUME_ID" --output table
aws ssm get-command-invocation --command-id "$command_id" --instance-id "$INSTANCE_ID" --output json
# The attached filesystem stays mounted; no unmount or reboot is issued.
