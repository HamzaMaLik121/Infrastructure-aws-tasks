#!/usr/bin/env bash
set -euo pipefail
cd "$(dirname "$0")"
REGION="${AWS_REGION:-ap-south-1}"
SOURCE_ENI="${1:?Usage: ./analyze-path.sh SOURCE_ENI DESTINATION_IP PORT}"
DESTINATION_IP="${2:?Missing destination IP}"
PORT="${3:?Missing destination port}"
mkdir -p evidence
PATH_ID=$(aws ec2 create-network-insights-path --region "$REGION" \
  --source "$SOURCE_ENI" --destination-ip "$DESTINATION_IP" \
  --protocol tcp --destination-port "$PORT" \
  --query 'NetworkInsightsPath.NetworkInsightsPathId' --output text)
echo "Path: $PATH_ID"
ANALYSIS_ID=$(aws ec2 start-network-insights-analysis --region "$REGION" \
  --network-insights-path-id "$PATH_ID" \
  --query 'NetworkInsightsAnalysis.NetworkInsightsAnalysisId' --output text)
echo "Analysis: $ANALYSIS_ID"
for attempt in {1..30}; do
  STATUS=$(aws ec2 describe-network-insights-analyses --region "$REGION" \
    --network-insights-analysis-ids "$ANALYSIS_ID" \
    --query 'NetworkInsightsAnalyses[0].Status' --output text)
  echo "Status: $STATUS"
  [[ "$STATUS" == "succeeded" || "$STATUS" == "failed" ]] && break
  sleep 10
done
aws ec2 describe-network-insights-analyses --region "$REGION" \
  --network-insights-analysis-ids "$ANALYSIS_ID" --output json \
  | tee "evidence/reachability-${ANALYSIS_ID}.json"
echo "After recording the result, delete the path with ./cleanup-analysis.sh $PATH_ID"
