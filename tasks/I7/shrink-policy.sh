#!/usr/bin/env bash
set -euo pipefail
POLICY_ARN="${1:?Usage: ./shrink-policy.sh POLICY_ARN NEW_POLICY_JSON}"
POLICY_FILE="${2:?Provide the reviewed least-privilege policy JSON}"
[[ -s "$POLICY_FILE" ]] || { echo "Policy file is empty or missing."; exit 1; }
aws iam get-policy --policy-arn "$POLICY_ARN" > evidence/policy-before-metadata.json
OLD_VERSION=$(aws iam get-policy --policy-arn "$POLICY_ARN" --query 'Policy.DefaultVersionId' --output text)
aws iam get-policy-version --policy-arn "$POLICY_ARN" --version-id "$OLD_VERSION" > evidence/policy-before.json
aws accessanalyzer validate-policy --policy-document "file://$POLICY_FILE" --policy-type IDENTITY_POLICY > evidence/policy-validation-new.json
python3 - <<'PYCODE'
import json,sys
findings=json.load(open("evidence/policy-validation-new.json")).get("findings", [])
bad=[f for f in findings if f.get("findingType") in ("ERROR","SECURITY_WARNING")]
for f in findings: print(f.get("findingType"),f.get("issueCode"),f.get("findingDetails"))
if bad: raise SystemExit("Policy has ERROR/SECURITY_WARNING findings; refusing to activate.")
PYCODE
echo "Review before/after JSON and policy validation. This changes the default policy version."
read -r -p "Type SET-NEW-DEFAULT to create and activate the new version: " answer
[[ "$answer" == "SET-NEW-DEFAULT" ]] || { echo Cancelled; exit 1; }
NEW_VERSION=$(aws iam create-policy-version --policy-arn "$POLICY_ARN" --policy-document "file://$POLICY_FILE" --set-as-default --query PolicyVersion.VersionId --output text)
aws iam get-policy-version --policy-arn "$POLICY_ARN" --version-id "$NEW_VERSION" > evidence/policy-after.json
echo "New default version: $NEW_VERSION. Keep prior version for rollback."
