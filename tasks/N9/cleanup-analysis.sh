#!/usr/bin/env bash
set -euo pipefail
REGION="${AWS_REGION:-ap-south-1}"
PATH_ID="${1:?Usage: ./cleanup-analysis.sh NETWORK_INSIGHTS_PATH_ID}"
aws ec2 delete-network-insights-path --region "$REGION" --network-insights-path-id "$PATH_ID"
echo "Deleted Reachability Analyzer path. Analysis history remains subject to AWS service retention."
