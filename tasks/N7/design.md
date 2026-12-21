# N7 — Transit Gateway, isolated VPC connectivity and private DNS

## Architecture

N7 reuses the development VPC created by N2 (`10.0.0.0/16`). It creates the missing production (`10.2.0.0/16`), shared-services (`10.3.0.0/16`) and partner (`10.100.0.0/16`) VPCs.

A Transit Gateway connects all four VPCs. Each VPC has three dedicated attachment subnets across three Availability Zones. The dev VPC also receives three dedicated tasks-api subnets (`10.0.80.0/24` through `10.0.82.0/24`).

## Routing and isolation

- Dev has a route to shared services.
- Prod has a route to shared services.
- Shared services has routes to dev and prod.
- Dev and prod have separate TGW route tables and no route to each other.
- Partner's TGW route table contains only the three tasks-api subnet prefixes.
- Partner VPC routes only those tasks-api prefixes through the TGW.
- The tasks-api subnet route tables include the partner return path.

The dedicated tasks-api security group is created with no assumed listener port. Set `tasks_api_port` only after confirming the application configuration, then attach this security group to the actual API target. Routing alone is not application-level authorization.

## Private service discovery

N7 creates a Route 53 private hosted zone (`internal.bootcamp` by default) in the shared-services VPC and associates it with dev, prod and partner. Optional CNAME records are created only when real private endpoint DNS names are supplied.

No monitoring service or tasks-api load balancer is deployed by this task. Their DNS targets remain null until those services exist.

## Design alternatives

### Transit Gateway versus VPC peering

VPC peering is straightforward for a small number of VPCs, but a full mesh grows as n(n-1)/2 connections: 6 for 4 VPCs and 435 for 30. Transit Gateway centralizes attachments and route-table policy. It has additional hourly and data-processing costs, but reduces operational complexity as the network grows.

### Shared routing versus isolated route tables

A single propagated route table would simplify configuration but could expose dev and prod to each other. Dedicated TGW route tables make the permitted paths explicit and auditable.

## Deployment dependencies and limitations

- Apply N2 before N7; N7 looks up the N2 VPC by its `Name=N2-mumbai-dev` tag.
- After N2 exists, populate `dev_route_table_ids` with its private app route-table IDs so dev workloads can reach shared services.
- Verify the application listener before setting `tasks_api_port`.
- Deploy the actual API target and monitoring service before setting their DNS endpoint variables.
- Attach the generated partner-only security group to the API target and audit any other security groups attached to that target.
- This configuration assumes all four VPCs are in the same AWS account and region.
- The assignment's default region is ap-south-1; this project uses ap-south-1.

## Cost and cleanup

Transit Gateway, VPC resources and Route 53 resources can incur charges. Apply only when ready to test, collect evidence, and tear down the same day using the task's teardown procedure.
