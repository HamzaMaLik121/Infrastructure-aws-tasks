# I2 — An access model for the people

**Working status:** IAM groups, users, policies and memberships were applied in the lab during the previous execution. Preserve the existing I2 Terraform state and live IAM identities. Do not reapply or destroy blindly.

Terraform task for the AntonX AWS Architecture Tasks. It follows the existing I1 conventions: Terraform >= 1.5, AWS provider >= 5.0, separate `.tf` files, `build.sh`, `teardown.sh`, and evidence under `evidence/`.

## Region and account

- Region: `ap-south-1` (PDF default; IAM resources are global). Preserve the existing I2 state and do not reapply merely to change region.
- Account ID is discovered dynamically with `aws_caller_identity`; no account ID is hard-coded.
- Existing IAM user `assignment` is treated as the CTO's named identity and is added to `I2-CTO-Admins`.

## Groups

- `I2-CTO-Admins`: AdministratorAccess through the group.
- `I2-Developers`: custom inventory/configuration read without S3 object access, plus selected EC2 changes for resources tagged `Env=dev` or `Env=staging`, with an explicit deny for those changes on `Env=prod`.
- `I2-DevOps-Contractor`: custom inventory/configuration read pending an explicitly approved infrastructure write scope. This intentionally avoids granting broad admin access or an unsafe IAM escalation path.
- `I2-Finance`: billing and budget visibility.
- `I2-Auditors`: SecurityAudit plus explicit denies for common customer-data retrieval APIs.

All five groups receive the MFA enforcement policy. The policy permits MFA-device enrollment operations and `sts:GetSessionToken` so a user can establish an MFA-authenticated CLI session. Users must enroll MFA devices themselves; Terraform does not handle MFA seed material or passwords.

## Verification still required / known limitations

1. The source archive is a source-only snapshot. Local Terraform state remains on your Mac and must not be overwritten.
2. Terraform creates placeholder IAM users for developers, contractor, finance and auditors. Change their names in `terraform.tfvars` if required.
3. The existing `assignment` user is added to the CTO group. The earlier direct `AdministratorAccess` attachment has been detached; admin access now comes only through `I2-CTO-Admins`.
4. Existing IAM users (`mac`, `ec2`, `shoplite-github-deploy`) are not modified. Audit them separately; this task must not break ShopLite or EC2 workloads.
5. The contractor is deliberately read-only until a least-privilege infrastructure scope is approved. Do not claim the contractor can build infrastructure yet.
6. SecurityAudit is broad configuration visibility, but no single generic policy can guarantee no customer data exposure across every AWS service. The explicit deny covers common data APIs; test the actual data services in this account.
7. AWS IAM `Describe` APIs often require `Resource="*"`. The access matrix is expected behavior, not actual test evidence.
8. Finance access may also require enabling IAM user/role access to billing in the AWS Billing console account settings.

## Safe workflow

```bash
./build.sh
terraform apply tfplan
```

Review the plan before applying. It creates seven new IAM users, five groups, policies and memberships. It does not create console passwords or access keys. Configure console passwords and MFA separately and securely.

## MFA CLI session

After a user's MFA device is enrolled:

```bash
aws sts get-session-token \
  --serial-number arn:aws:iam::ACCOUNT_ID:mfa/USERNAME \
  --token-code 123456 \
  --duration-seconds 3600
```

Use the returned temporary credentials in a named AWS CLI profile or environment. Never commit session credentials.

## Verification checklist

- [ ] All users belong to the correct group; no permissions are attached directly to individuals.
- [ ] Every user has MFA enrolled.
- [ ] Long-term access key without MFA session is denied.
- [ ] Auditor can list buckets and read configurations but cannot download an object.
- [ ] Finance can open bills/budgets but cannot list EC2 instances.
- [ ] Developer can change dev/staging resources but cannot stop an `Env=prod` instance.
- [ ] Contractor's approved scope and six-month offboarding date are documented.
- [ ] At least 12 actions tested for every human group; actual results saved in `evidence/`.

## Future at 100 staff

Use AWS Organizations for account boundaries and IAM Identity Center integrated with the company identity provider for workforce SSO and permission sets. The course instructions say organization/Paid-plan work must be done in the instructor's sandbox, not this Free plan lab account.
