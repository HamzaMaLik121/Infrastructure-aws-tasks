#!/usr/bin/env bash
set -euo pipefail
cd "$(dirname "$0")"
export AWS_REGION="${AWS_REGION:-ap-south-1}"
echo "I7 read-only IAM access review"
aws sts get-caller-identity --region "$AWS_REGION"
./review.sh
echo "Review inventory collected. No IAM changes were made."
