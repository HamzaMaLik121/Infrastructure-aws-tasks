#!/usr/bin/env bash
set -euo pipefail
cd "$(dirname "$0")"
REGION="${AWS_REGION:-ap-south-1}"
OUT="evidence"
mkdir -p "$OUT"

echo "Caller: $(aws sts get-caller-identity --region "$REGION" --query Arn --output text)"
aws iam generate-credential-report --region "$REGION" >/dev/null
for attempt in {1..20}; do
  STATUS="$(aws iam generate-credential-report --region "$REGION" --query State --output text)"
  [[ "$STATUS" == "COMPLETE" ]] && break
  sleep 2
done
[[ "$STATUS" == "COMPLETE" ]] || { echo "Credential report not ready."; exit 1; }
aws iam get-credential-report --region "$REGION" --query Content --output text |
  python3 -c 'import sys,base64; sys.stdout.buffer.write(base64.b64decode(sys.stdin.read()))' > "$OUT/credential-report.csv"
aws iam list-users --region "$REGION" --output json > "$OUT/iam-users.json"
aws iam list-groups --region "$REGION" --output json > "$OUT/iam-groups.json"
aws iam list-roles --region "$REGION" --output json > "$OUT/iam-roles.json"

python3 - "$REGION" "$OUT" <<'PYCODE'
import json, pathlib, subprocess, sys
region, out = sys.argv[1], pathlib.Path(sys.argv[2])
def aws(*args):
    return json.loads(subprocess.check_output(["aws", *args, "--region", region, "--output", "json"], text=True))
users=aws("iam","list-users").get("Users", [])
groups=aws("iam","list-groups").get("Groups", [])
for u in users:
    name=u["UserName"]
    (out/f"user-{name}-attached-policies.json").write_text(json.dumps(aws("iam","list-attached-user-policies","--user-name",name),indent=2))
    (out/f"user-{name}-inline-policies.json").write_text(json.dumps(aws("iam","list-user-policies","--user-name",name),indent=2))
    keys=aws("iam","list-access-keys","--user-name",name).get("AccessKeyMetadata",[])
    last=[]
    for k in keys:
        last.append(aws("iam","get-access-key-last-used","--access-key-id",k["AccessKeyId"]))
    (out/f"keys-{name}.json").write_text(json.dumps({"AccessKeyMetadata":keys,"LastUsed":last},indent=2))
for g in groups:
    name=g["GroupName"]
    (out/f"group-{name}-attached-policies.json").write_text(json.dumps(aws("iam","list-attached-group-policies","--group-name",name),indent=2))
    (out/f"group-{name}-inline-policies.json").write_text(json.dumps(aws("iam","list-group-policies","--group-name",name),indent=2))
print(f"Collected {len(users)} users and {len(groups)} groups. No IAM changes were made.")
PYCODE
