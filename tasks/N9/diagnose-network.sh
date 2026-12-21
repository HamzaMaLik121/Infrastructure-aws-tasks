#!/usr/bin/env bash
set -euo pipefail
REGION="${AWS_REGION:-ap-south-1}"
mkdir -p evidence
aws ec2 describe-route-tables --region "$REGION" > evidence/route-tables.json
aws ec2 describe-network-acls --region "$REGION" > evidence/network-acls.json
aws ec2 describe-security-groups --region "$REGION" > evidence/security-groups.json
aws ec2 describe-nat-gateways --region "$REGION" > evidence/nat-gateways.json
aws ec2 describe-vpc-peering-connections --region "$REGION" > evidence/vpc-peerings.json
aws ec2 describe-transit-gateway-attachments --region "$REGION" > evidence/tgw-attachments.json
aws ec2 describe-vpc-endpoints --region "$REGION" > evidence/vpc-endpoints.json
echo "Read-only snapshots collected. Query VPC Flow Logs and run Reachability Analyzer for the exact failed path."
