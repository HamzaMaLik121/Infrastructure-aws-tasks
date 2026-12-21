# X1 monthly cost estimate — planning model

Region: `ap-south-1`. This is a planning estimate, not a live AWS Pricing Calculator export. Prices vary by date, AZ, OS, utilization, data transfer and discounts. Re-enter these quantities in AWS Pricing Calculator before approval.

| Cost driver | Planning quantity | Approximate monthly range |
|---|---:|---:|
| EC2 stable/canary | 3 x `t3.micro`, 730 hours | $23–30 |
| Application Load Balancer | 1 ALB, 730 hours, low LCU | $18–30 |
| RDS PostgreSQL | 1 x `db.t4g.micro`, 20 GiB gp3, 7-day backup | $15–25 |
| Global Accelerator | 1 accelerator, 2 static IPv4s, low traffic | $18–25 plus data transfer |
| EBS root volumes | 3 encrypted gp3 boot volumes | $2–5 |
| S3 logs, requests and transfer | Low-volume demo | $1–5 |
| **Indicative total** | Lab left running continuously | **$77–120/month** |

Largest cost drivers are EC2 instance-hours, ALB/LCU hours, and RDS instance/storage hours; Global Accelerator is another material fixed charge. C4 backup storage and cross-region copies are additional and depend on protected data size/change rate. Costs can be reduced by setting ASGs to zero, deleting the stack after screenshots, and avoiding Global Accelerator except during the C8 test. Do not leave billable resources running unattended.
