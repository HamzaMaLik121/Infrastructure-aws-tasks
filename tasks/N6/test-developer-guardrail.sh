#!/usr/bin/env bash
set -euo pipefail
cd "$(dirname "$0")"

PRINCIPAL_ARN="${1:?Usage: ./test-developer-guardrail.sh DEVELOPER_PRINCIPAL_ARN}"
mkdir -p evidence

aws iam simulate-principal-policy \
  --policy-source-arn "$PRINCIPAL_ARN" \
  --action-names \
    ec2:ModifyVpcBlockPublicAccessOptions \
    ec2:CreateVpcBlockPublicAccessExclusion \
    ec2:ModifyVpcBlockPublicAccessExclusion \
    ec2:DeleteVpcBlockPublicAccessExclusion \
  --resource-arns '*' \
  --output json | tee evidence/developer-guardrail-simulation.json

python3 - <<'PY'
import json
data = json.load(open("evidence/developer-guardrail-simulation.json"))
results = data.get("EvaluationResults", [])
failed = []
for item in results:
    action = item.get("EvalActionName")
    decision = item.get("EvalDecision")
    print(f"{action}: {decision}")
    if decision != "explicitDeny":
        failed.append(action)
if failed:
    raise SystemExit("FAIL: Missing explicit deny for: " + ", ".join(failed))
print("PASS: All tested BPA changes are explicitly denied.")
PY
