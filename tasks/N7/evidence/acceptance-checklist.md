# N7 acceptance checklist

## Terraform foundation
- [ ] N2 development VPC found by its Name tag.
- [ ] Production, shared-services and partner VPCs created.
- [ ] Three TGW attachment subnets created per VPC across three AZs.
- [ ] Transit Gateway and four isolated route tables created.
- [ ] Dev and prod have no route to each other.
- [ ] Dev and prod can reach shared services.
- [ ] Partner TGW routes contain only the dedicated tasks-api subnet prefixes.
- [ ] Partner VPC routes only to the tasks-api subnet prefixes.
- [ ] Private hosted zone created and associated with all required VPCs.

## Application integration — pending actual services
- [ ] Confirm tasks-api listener port from application configuration.
- [ ] Deploy tasks-api into the dedicated API subnets.
- [ ] Attach the partner-only security group to the API target.
- [ ] Confirm partner can reach tasks-api on the verified port.
- [ ] Confirm partner cannot reach other dev, prod or shared resources.
- [ ] Deploy shared monitoring service.
- [ ] Add real private DNS endpoint records.
- [ ] Verify private service names resolve from each required VPC.

## Evidence still required
- [ ] Save Terraform plan and apply output.
- [ ] Save TGW route-table and VPC route-table evidence.
- [ ] Complete every row in connectivity-matrix.csv with actual test results.
- [ ] Tear down N7 resources the same day and save teardown evidence.

No connectivity test is marked as passed until it has actually been run.
