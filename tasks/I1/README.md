# I1 — Secure the AWS account before anyone joins

## Scope
Terraform configuration currently manages:
- IAM account password policy baseline (IAM users; it does not secure the root password).
- Multi-region CloudTrail management-event trail and a private/versioned S3 log bucket.
- EventBridge rule for root `ConsoleLogin` events, SNS topic/policy/target/email subscription.
- Monthly AWS Cost Budget with an 80% actual-spend notification threshold.

## Known environment
- AWS account: discovered at runtime with `aws sts get-caller-identity` (not hard-coded).
- Terraform provider region: `us-east-1`. This task is already applied and `terraform plan` shows no changes. Do not change it to `ap-south-1` without a reviewed migration plan; it would replace the live trail, bucket, SNS topic and EventBridge rule.
- Assignment default region: `ap-south-1`.
- Notification address: configured locally in `terraform.tfvars`; example file is safe to commit.
- Budget: USD 25/month; alert threshold is 80% actual spend (USD 20). A budget alert is not a hard spending cap.

## Previously verified from the conversation
- Terraform init/validate succeeded.
- Initial seven-resource apply succeeded; five CloudTrail/S3 resources were added later.
- Root credential report showed root MFA active and both root access keys inactive.
- Root sign-in CloudTrail event showed `userIdentity.type=Root` and `MFAUsed=Yes`.
- SNS direct publish test delivered an email to the configured address.
- EventBridge event-pattern synthetic test returned `true`.
- The actual root-login-to-email path was still awaiting end-to-end confirmation.
- Daily CLI identity was IAM user `mac`, with AdministratorAccess and an active access key. This is not a recommended final least-privilege state; I1 acceptance needs a named non-root identity for daily admin and evidence.

## Important cautions
- Root MFA and root access-key status are account-level controls; do not remove the root passkey.
- Do not assume the root notification works merely because a synthetic pattern test and direct SNS test pass. Perform a fresh root login and confirm receipt at the configured notification inbox.
- Audit externally shared resources separately (S3, snapshots/AMIs, ECR, KMS, IAM trust/resource policies, etc.) and document every finding.
- Review the CloudTrail addition and its cost/necessity before final submission.
- `terraform destroy` removes managed I1 resources; do not run casually.

## Build
Run `./build.sh`, review the plan, then apply it. The build script does not apply automatically.

## Source archive safety note
The public-key file `assignment-public-key.asc` in the source archive is zero bytes. `build.sh` now refuses to plan until a valid PGP public key is provided. The existing applied I1 state/resources are preserved; do not rerun the login-profile resource just to regenerate files. The final root-login-to-email path still needs a real end-to-end test.
