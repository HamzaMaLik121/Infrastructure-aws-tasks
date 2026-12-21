#!/usr/bin/env bash
set -euo pipefail
USER_NAME="${1:?Usage: ./tag-user.sh IAM_USERNAME Tracking|Pickups}"
SQUAD="${2:?Specify Tracking or Pickups}"
case "$SQUAD" in
  Tracking|Pickups) ;;
  *) echo "Squad must be Tracking or Pickups."; exit 2 ;;
esac
aws iam tag-user --user-name "$USER_NAME" --tags "Key=Squad,Value=$SQUAD"
aws iam add-user-to-group --user-name "$USER_NAME" --group-name I2-Developers
aws iam list-user-tags --user-name "$USER_NAME"
echo "No IAM policy was changed."
