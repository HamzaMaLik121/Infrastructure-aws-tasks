# I4 — Design record: Access for the monitoring vendor

## Problem
A SaaS monitoring vendor in its own AWS account needs inventory and metrics access without IAM users or long-lived keys.

## Options considered
| Option | Description | Benefits | Trade-offs |
|---|---|---|---|
| Cross-account role | Vendor assumes narrowly scoped role with sts:ExternalId. | No vendor IAM users or keys. | Requires partner coordination and CloudTrail review. |
| IAM user and access key | Create a vendor IAM user. | Simple initial setup. | Long-lived credential and confused-deputy risk. |

## Chosen design
Create I4-MonitoringVendorReadOnly trusted only by partner account plus external ID; allow EC2 Describe and CloudWatch metrics only.

## What I give up
Metadata still reveals infrastructure shape; external ID is a confused-deputy safeguard, not a password.

## Validation
For each acceptance criterion, save the exact command, trimmed output, and one sentence explaining what it proves. A plan is not deployment evidence.

## Region and tags
ap-south-1 is the PDF region; new resources use Project=bootcamp, Owner=Hamza, Env=lab.
