#!/usr/bin/env bash
set -euo pipefail
USER_NAME="${1:?Usage: ./offboard.sh IAM_USERNAME}"
OUT="evidence"
mkdir -p "$OUT"
echo "Target: $USER_NAME"
echo "Caller: $(aws sts get-caller-identity --query Arn --output text)"
aws iam get-user --user-name "$USER_NAME" >/dev/null
aws iam list-access-keys --user-name "$USER_NAME" --output json | tee "$OUT/offboard-keys-before.json"
aws iam list-groups-for-user --user-name "$USER_NAME" --output json | tee "$OUT/offboard-groups-before.json"
aws iam list-attached-user-policies --user-name "$USER_NAME" --output json | tee "$OUT/offboard-attached-policies-before.json"
aws iam list-user-policies --user-name "$USER_NAME" --output json | tee "$OUT/offboard-inline-policies-before.json"
read -r -p "Type OFFBOARD-$USER_NAME to disable login, deactivate keys and remove user grants/memberships: " confirm
[[ "$confirm" == "OFFBOARD-$USER_NAME" ]] || { echo Cancelled; exit 1; }
aws iam delete-login-profile --user-name "$USER_NAME" 2>/dev/null || true
python3 - "$USER_NAME" "$OUT/offboard-keys-before.json" "$OUT/offboard-groups-before.json" "$OUT/offboard-attached-policies-before.json" "$OUT/offboard-inline-policies-before.json" <<'PYCODE'
import json,sys,subprocess
user,keys_file,groups_file,attached_file,inline_file=sys.argv[1:]
def run(args):
    subprocess.run(["aws",*args],check=True)
for item in json.load(open(keys_file)).get("AccessKeyMetadata",[]):
    run(["iam","update-access-key","--user-name",user,"--access-key-id",item["AccessKeyId"],"--status","Inactive"])
for item in json.load(open(attached_file)).get("AttachedPolicies",[]):
    run(["iam","detach-user-policy","--user-name",user,"--policy-arn",item["PolicyArn"]])
for policy_name in json.load(open(inline_file)).get("PolicyNames",[]):
    run(["iam","delete-user-policy","--user-name",user,"--policy-name",policy_name])
for group in json.load(open(groups_file)).get("Groups",[]):
    run(["iam","remove-user-from-group","--user-name",user,"--group-name",group["GroupName"]])
PYCODE
echo "Offboarding actions complete. Verify no login profile, no active keys, no user grants or group memberships. User was not deleted."
