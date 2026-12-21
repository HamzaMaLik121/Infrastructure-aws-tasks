#!/usr/bin/env bash
set -euo pipefail
# Existing I2 users are tagged; no user is created or deleted by this task.
for USER in developer-01 developer-02; do
  aws iam tag-user --user-name "$USER" --tags Key=Squad,Value=Tracking
done
for USER in developer-03 developer-04; do
  aws iam tag-user --user-name "$USER" --tags Key=Squad,Value=Pickups
done
echo "Squad tags applied to existing I2 developers. Verify with aws iam list-user-tags."
