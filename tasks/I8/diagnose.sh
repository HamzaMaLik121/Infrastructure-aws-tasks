#!/usr/bin/env bash
set -euo pipefail
PRINCIPAL_ARN="${1:?Usage: ./diagnose.sh PRINCIPAL_ARN ACTION RESOURCE [REGION]}"
ACTION="${2:?Missing action}"
RESOURCE="${3:?Missing resource ARN}"
REGION="${4:-ap-south-1}"
aws iam simulate-principal-policy --policy-source-arn "$PRINCIPAL_ARN" --action-names "$ACTION" --resource-arns "$RESOURCE" --region "$REGION" --output json
