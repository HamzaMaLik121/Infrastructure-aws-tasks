# Cost-bearing tasks and teardown discipline

The PDF marks **N3, N7, C3, C8 and X1** as costs-money/small-cost tasks. N3 Regional NAT and EIPs incur hourly charges; N7 Transit Gateway attachments incur hourly charges; C3 storage, C8 load balancer and X1 production-style resources can also incur charges. N9 Reachability Analyzer may charge per analysis. N6's temporary EC2 test instance and N4 Flow Logs also have small ongoing charges while deployed.

For every billable task: build → test → capture evidence → run that task's teardown in the same sitting → verify resource deletion. Save teardown output.

After teardown, check for:
- NAT gateways and their automatically created route tables.
- Attached and unattached Elastic IP addresses.
- Transit Gateways, attachments and routes.
- Load balancers and target groups.
- Auto Scaling groups, launch templates and warm pools.
- EBS volumes, snapshots and cross-region copies.
- Temporary test instances and CloudWatch log groups.
- Reachability Analyzer paths created for N9.

Regional NAT is billed per active AZ-hour, not just one resource-hour. EIP charges are separate. Use AWS Pricing Calculator and the actual region/traffic volume before deployment.
