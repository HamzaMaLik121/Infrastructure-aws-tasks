#!/bin/bash
set -u

ACCOUNT="$(aws sts get-caller-identity --query Account --output text)"
# I1 is already deployed in us-east-1; keep this default to avoid changing live resources.
REGION="${AWS_REGION:-us-east-1}"
BUDGET="i1-monthly-account-cost"
STAMP=$(date +"%Y%m%d-%H%M%S")

mkdir -p evidence
REPORT="evidence/I1-final-audit-$STAMP.txt"

exec > >(tee "$REPORT") 2>&1

section() {
  printf '\n\n========== %s ==========\n' "$1"
}

check() {
  printf '\n--- %s ---\n' "$1"
  shift
  "$@" 2>&1 || true
}

section "ACCOUNT IDENTITY"
aws sts get-caller-identity

section "RESOURCE SHARING - AWS RAM"
check "Resource shares owned by this account" \
  aws ram get-resource-shares --resource-owner SELF --region "$REGION"
check "Resource shares shared with this account" \
  aws ram get-resource-shares --resource-owner OTHER-ACCOUNTS --region "$REGION"

section "S3 PUBLIC ACCESS"
check "Account-level S3 public access block" \
  aws s3control get-public-access-block --account-id "$ACCOUNT" --region "$REGION"

BUCKETS=$(aws s3api list-buckets --query 'Buckets[].Name' --output text 2>/dev/null || true)

for BUCKET in $BUCKETS; do
  printf '\n--- S3 BUCKET: %s ---\n' "$BUCKET"
  check "Public access block" aws s3api get-public-access-block --bucket "$BUCKET"
  check "Public policy status" aws s3api get-bucket-policy-status --bucket "$BUCKET"
  check "Bucket policy" aws s3api get-bucket-policy --bucket "$BUCKET"
  check "Bucket ACL" aws s3api get-bucket-acl --bucket "$BUCKET"
done

section "IAM ROLE TRUST POLICIES"
ROLES=$(aws iam list-roles --query 'Roles[].RoleName' --output text 2>/dev/null || true)

for ROLE in $ROLES; do
  check "Trust policy: $ROLE" \
    aws iam get-role --role-name "$ROLE" --query 'Role.AssumeRolePolicyDocument' --output json
done

section "EC2 SHARED AMIS"
check "Owned AMIs and launch permissions" \
  aws ec2 describe-images --owners self \
  --query 'Images[].{ImageId:ImageId,Name:Name,LaunchPermissions:LaunchPermissions}' \
  --output json --region "$REGION"

section "EC2 SHARED SNAPSHOTS"
check "Owned snapshots and external restore permissions" \
  aws ec2 describe-snapshots --owner-ids self \
  --query 'Snapshots[].{SnapshotId:SnapshotId,Description:Description,RestorableByUserIds:RestorableByUserIds}' \
  --output json --region "$REGION"

section "ECR REPOSITORY POLICIES"
REPOS=$(aws ecr describe-repositories --region "$REGION" --query 'repositories[].repositoryName' --output text 2>/dev/null || true)

for REPO in $REPOS; do
  check "ECR policy: $REPO" \
    aws ecr get-repository-policy --repository-name "$REPO" --region "$REGION"
done

section "LAMBDA RESOURCE POLICIES"
FUNCTIONS=$(aws lambda list-functions --region "$REGION" --query 'Functions[].FunctionName' --output text 2>/dev/null || true)

for FUNCTION in $FUNCTIONS; do
  check "Lambda policy: $FUNCTION" \
    aws lambda get-policy --function-name "$FUNCTION" --region "$REGION"
done

section "SNS TOPIC POLICIES"
TOPICS=$(aws sns list-topics --region "$REGION" --query 'Topics[].TopicArn' --output text 2>/dev/null || true)

for ARN in $TOPICS; do
  check "SNS policy: $ARN" \
    aws sns get-topic-attributes --topic-arn "$ARN" --region "$REGION" \
    --query 'Attributes.Policy' --output text
done

section "SQS QUEUE POLICIES"
QUEUES=$(aws sqs list-queues --region "$REGION" --query 'QueueUrls[]' --output text 2>/dev/null || true)

for QUEUE in $QUEUES; do
  check "SQS policy: $QUEUE" \
    aws sqs get-queue-attributes --queue-url "$QUEUE" \
    --attribute-names Policy --region "$REGION"
done

section "MONTHLY BUDGET CONFIGURATION"
check "Budget details" \
  aws budgets describe-budget --account-id "$ACCOUNT" --budget-name "$BUDGET"

check "Budget notification configuration" \
  aws budgets describe-notifications-for-budget \
  --account-id "$ACCOUNT" --budget-name "$BUDGET"

check "80 percent actual-spend notification subscribers" \
  aws budgets describe-subscribers-for-notification \
  --account-id "$ACCOUNT" \
  --budget-name "$BUDGET" \
  --notification '{"NotificationType":"ACTUAL","ComparisonOperator":"GREATER_THAN","Threshold":80,"ThresholdType":"PERCENTAGE"}'

section "TERRAFORM VALIDATION"
terraform validate

section "AUDIT COMPLETE"
printf 'Evidence saved to: %s\n' "$REPORT"
printf 'Review every AccessDenied or other error before treating a check as complete.\n'
