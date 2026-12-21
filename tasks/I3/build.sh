#!/usr/bin/env bash
set -euo pipefail
cd "$(dirname "$0")"

REGION="${AWS_REGION:-ap-south-1}"
ACCOUNT_ID="$(aws sts get-caller-identity --query Account --output text)"
BUCKET="bootcamp-i3-workloads-${ACCOUNT_ID}-${REGION}"
TMP_DIR="$(mktemp -d)"
trap 'rm -rf "$TMP_DIR"' EXIT

echo "===== VALIDATING IAM POLICIES ====="
python3 - "$BUCKET" "$TMP_DIR" <<'PYCODE'
import json, pathlib, sys
bucket, out = sys.argv[1], pathlib.Path(sys.argv[2])
for name in ("notes-api", "tasks-api", "nightly-reconciliation"):
    source = pathlib.Path("policies") / f"{name}.json"
    policy = source.read_text().replace("@@BUCKET_ARN@@", f"arn:aws:s3:::{bucket}")
    json.loads(policy)
    (out / f"{name}.json").write_text(policy)
PYCODE
for POLICY in "$TMP_DIR"/*.json; do
  aws accessanalyzer validate-policy --policy-document "file://${POLICY}" \
    --policy-type IDENTITY_POLICY --region "$REGION" --output json > "$TMP_DIR/result.json"
  python3 - "$TMP_DIR/result.json" <<'PYCODE'
import json, sys
findings=json.load(open(sys.argv[1])).get("findings", [])
bad=[f for f in findings if f.get("findingType") in ("ERROR","SECURITY_WARNING")]
for f in findings: print(f.get("findingType"), f.get("issueCode"), f.get("findingDetails"))
if bad: raise SystemExit("Policy validation failed.")
print("PASS: no policy errors or security warnings.")
PYCODE
done

echo "===== TERRAFORM VALIDATION AND PLAN ONLY ====="
terraform fmt -recursive
terraform init
terraform validate
terraform plan -out=tfplan
echo "No automatic apply. Review with: terraform show tfplan"
echo "Apply manually only if the reviewed plan is expected: terraform apply tfplan"
