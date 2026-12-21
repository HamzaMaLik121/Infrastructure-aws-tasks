# Screenshot Guide (paste each heading into Word, then the screenshot under it)

Region for all links: **Mumbai (ap-south-1)** unless the link says Singapore. Take screenshots **before** running any teardown script.

## I1 — Secure the account before anyone joins (Core)
Link: https://us-east-1.console.aws.amazon.com/iam/home#/security_credentials
Also: https://us-east-1.console.aws.amazon.com/cloudtrail/home?region=us-east-1#/dashboard
Capture: root MFA on, root access keys off, CloudTrail trail on, account password policy.

## I2 — An access model for the people (Core)
Link: https://us-east-1.console.aws.amazon.com/iam/home#/users
Groups: https://us-east-1.console.aws.amazon.com/iam/home#/groups
Capture: users list, groups list, group policies, access-matrix test output.

## I3 — Identities for the workloads (Core)
Link: https://us-east-1.console.aws.amazon.com/iam/home#/roles
S3 bucket: https://ap-south-1.console.aws.amazon.com/s3/buckets/bootcamp-i3-workloads-418059030300-ap-south-1?region=ap-south-1
EC2 workloads: https://ap-south-1.console.aws.amazon.com/ec2/home?region=ap-south-1#Instances:
SSM sessions: https://ap-south-1.console.aws.amazon.com/systems-manager/session-manager/sessions?region=ap-south-1
Capture: three I3 roles (notes-api, tasks-api, nightly-reconciliation), bucket permissions/encryption/versioning, instance profiles, test-access output.

## I5 — Team self-service without a policy per person (Advanced)
Link: https://us-east-1.console.aws.amazon.com/iam/home#/groups
Users: https://us-east-1.console.aws.amazon.com/iam/home#/users
Capture: I2-Developers group with ABAC policy attached, developer permission tests.

## N1 — An address plan for the next five years (Core, no cost)
Link: none (no AWS resource). Open `tasks/N1/evidence/cidr-overlap-check.txt`, `network-plan.csv`, `subnet-plan.csv`.
Capture: CIDR plan table and overlap checker PASS output.

## N2 — The VPC layout (Core)
VPC: https://ap-south-1.console.aws.amazon.com/vpcs/home?region=ap-south-1#VpcDetails:VpcId=vpc-06ba95fbb45bce509
Subnets: https://ap-south-1.console.aws.amazon.com/vpcs/home?region=ap-south-1#Subnets:
Route tables: https://ap-south-1.console.aws.amazon.com/vpcs/home?region=ap-south-1#RouteTables:
Capture: N2-mumbai-dev VPC 10.0.0.0/16, 9 subnets across 3 AZs, public and private route tables, associations.

## N3 — Internet egress for private servers (Advanced)
NAT gateways: https://ap-south-1.console.aws.amazon.com/vpcs/home?region=ap-south-1#NatGateways:
Elastic IPs: https://ap-south-1.console.aws.amazon.com/ec2/home?region=ap-south-1#Addresses:
Route tables: https://ap-south-1.console.aws.amazon.com/vpcs/home?region=ap-south-1#RouteTables:
Capture: regional NAT gateway, EIPs, private app route tables with 0.0.0.0/0 to NAT, egress test output.

## N4 — Filtering traffic between tiers (Core)
Security groups: https://ap-south-1.console.aws.amazon.com/vpcs/home?region=ap-south-1#SecurityGroups:
Network ACLs: https://ap-south-1.console.aws.amazon.com/vpcs/home?region=ap-south-1#NetworkAcls:
Flow logs: https://ap-south-1.console.aws.amazon.com/cloudwatch/home?region=ap-south-1#logsV2:log-groups
Capture: N4-alb-sg, N4-app-sg, N4-db-sg rules, NACL rules, flow log group `/aws/vpc/N4-flow-logs`, reachability matrix.

## N5 — Admin access to private servers (Core)
IAM roles: https://us-east-1.console.aws.amazon.com/iam/home#/roles
IAM groups: https://us-east-1.console.aws.amazon.com/iam/home#/groups
SSM sessions: https://ap-south-1.console.aws.amazon.com/systems-manager/session-manager/sessions?region=ap-south-1
CloudTrail events: https://ap-south-1.console.aws.amazon.com/cloudtrail/home?region=ap-south-1#/events
Capture: N5-SSM-ManagedInstanceRole, N5-SSM-Operators group, Session Manager shell / port-forward, CloudTrail StartSession event.

## N7 — Connecting the partner and the shared-services VPC (Advanced)
Transit Gateway: https://ap-south-1.console.aws.amazon.com/vpcs/home?region=ap-south-1#TransitGateways:
VPCs: https://ap-south-1.console.aws.amazon.com/vpcs/home?region=ap-south-1#Vpcs:
Route 53 zones: https://console.aws.amazon.com/route53/v2/hostedzones
Capture: Transit Gateway, attachments for dev/prod/shared/partner, TGW route tables, private DNS zone `internal.bootcamp`, connectivity test output.

## N8 — The cost of IPv4 (Advanced)
VPC: https://ap-south-1.console.aws.amazon.com/vpcs/home?region=ap-south-1#VpcDetails:VpcId=vpc-06ba95fbb45bce509
Route tables: https://ap-south-1.console.aws.amazon.com/vpcs/home?region=ap-south-1#RouteTables:
EC2 instances: https://ap-south-1.console.aws.amazon.com/ec2/home?region=ap-south-1#Instances:
Capture: IPv6 CIDR on N2 VPC, egress-only internet gateway, IPv6 route `::/0` on app route tables, no public IPv4 on app instances, IPv6 test output.

## C1 — Launch standards for every instance (Core)
EC2 settings: https://ap-south-1.console.aws.amazon.com/ec2/home?region=ap-south-1#Settings:
AWS Config rules: https://ap-south-1.console.aws.amazon.com/config/home?region=ap-south-1#/rules
S3 config bucket: https://ap-south-1.console.aws.amazon.com/s3/buckets?region=ap-south-1
Capture: EBS encryption default on, IMDSv2 required, Config recorder on, required-tags rule, config bucket, IAM policy require-imdsv2.

## C2 — How software reaches an instance (Core)
S3 releases bucket: https://ap-south-1.console.aws.amazon.com/s3/buckets?region=ap-south-1
Parameter Store: https://ap-south-1.console.aws.amazon.com/systems-manager/parameters?region=ap-south-1
SSM documents: https://ap-south-1.console.aws.amazon.com/systems-manager/documents?region=ap-south-1
Capture: releases bucket versioning on, `/bootcamp/release/current` parameter, bootcamp-C2-SetRelease document, release instance role.

## C3 — Storage for a self-managed database (Advanced)
EBS volumes: https://ap-south-1.console.aws.amazon.com/ec2/home?region=ap-south-1#Volumes:
Capture: C3-gp3-benchmark and C3-gp3-baseline volumes, fio benchmark output (SSM command output).

## C4 — Backups and recovery for volumes (Core)
Backup vaults (Mumbai): https://ap-south-1.console.aws.amazon.com/backup/home?region=ap-south-1#/vaults
Backup plan: https://ap-south-1.console.aws.amazon.com/backup/home?region=ap-south-1#/plans
Backup vaults (Singapore DR): https://ap-southeast-1.console.aws.amazon.com/backup/home?region=ap-southeast-1#/vaults
Capture: primary vault bootcamp-c4-primary, DR vault bootcamp-c4-dr, backup plan daily/weekly, resource selection by tag.

## C5 — A scaling strategy for Rahbar's traffic (Advanced)
Auto Scaling groups: https://ap-south-1.console.aws.amazon.com/ec2/home?region=ap-south-1#AutoScalingGroups:
Load balancers: https://ap-south-1.console.aws.amazon.com/ec2/home?region=ap-south-1#LoadBalancers:
Capture: bootcamp-c5-stable-asg, scheduled actions c5-campaign-pre-scale and c5-campaign-return-to-baseline, target tracking policy, activity history, ALB bootcamp-c5-alb.

## C6 — Graceful launch and termination (Advanced)
Auto Scaling groups: https://ap-south-1.console.aws.amazon.com/ec2/home?region=ap-south-1#AutoScalingGroups:
Target groups: https://ap-south-1.console.aws.amazon.com/ec2/home?region=ap-south-1#TargetGroups:
Capture: bootcamp-c6-stable-asg lifecycle hook (termination), health check settings, deregistration delay 30s, target health, drain/launch evidence.

## C7 — Releases that roll themselves back (Advanced)
Target groups: https://ap-south-1.console.aws.amazon.com/ec2/home?region=ap-south-1#TargetGroups:
Load balancers: https://ap-south-1.console.aws.amazon.com/ec2/home?region=ap-south-1#LoadBalancers:
CloudWatch alarms: https://ap-south-1.console.aws.amazon.com/cloudwatch/home?region=ap-south-1#alarmsV2:
Lambda functions: https://ap-south-1.console.aws.amazon.com/lambda/home?region=ap-south-1#/functions
EventBridge rules: https://ap-south-1.console.aws.amazon.com/events/home?region=ap-south-1#/rules
Capture: bootcamp-c7-stable and bootcamp-c7-canary target groups, 90/10 listener weights, canary 5xx alarm, rollback Lambda, EventBridge rule, canary test output.

## C8 — The load balancing layer (Advanced)
Load balancers: https://ap-south-1.console.aws.amazon.com/ec2/home?region=ap-south-1#LoadBalancers:
Target groups: https://ap-south-1.console.aws.amazon.com/ec2/home?region=ap-south-1#TargetGroups:
Capture: bootcamp-c8-alb with 90/10 stable/canary weights, healthy targets, HTTP test output.
Note: Global Accelerator is blocked on the Free plan (`SubscriptionRequiredException`). HTTPS needs an ACM certificate ARN; with no ARN, C8 runs HTTP only. Add both in `tasks/C8/main.tf` after upgrading the account plan.

## C9 — AZ failure game day (Challenge)
Auto Scaling groups: https://ap-south-1.console.aws.amazon.com/ec2/home?region=ap-south-1#AutoScalingGroups:
Load balancers: https://ap-south-1.console.aws.amazon.com/ec2/home?region=ap-south-1#LoadBalancers:
Capture: bootcamp-c9-stable-asg spread across 3 AZs, runbook output, ALB target health before/after event, game-day timeline.

## X1 — Go-live design review (Challenge)
RDS databases: https://ap-south-1.console.aws.amazon.com/rds/home?region=ap-south-1#databases:
EC2 Auto Scaling: https://ap-south-1.console.aws.amazon.com/ec2/home?region=ap-south-1#AutoScalingGroups:
Load balancers: https://ap-south-1.console.aws.amazon.com/ec2/home?region=ap-south-1#LoadBalancers:
CloudWatch alarms: https://ap-south-1.console.aws.amazon.com/cloudwatch/home?region=ap-south-1#alarmsV2:
Capture: bootcamp-x1-capstone RDS instance, app ASG, ALB and target health, auto-rollback alarm, S3 logs/photos buckets, app `/health` output.
Note: Global Accelerator and HTTPS are skipped for the same Free plan/ACM reasons.

## App website (Docker)
Local URL: http://localhost:8080/
Capture: dashboard page, shipment detail drawer, new shipment form, http://localhost:8080/api/v2/status and http://localhost:8080/api/v2/shipments.

## Not applied (need partner / instructor sandbox / account limit)
- I4: partner account and external ID.
- I6: instructor sandbox contractor and bucket ARN.
- I8: instructor broken fixtures.
- N6: region-wide VPC Block Public Access test, restore to default-state/off after.
- N9: partner fault injection.
