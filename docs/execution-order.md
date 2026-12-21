# Execution order

The grading target is all 11 Core tasks, at least 8 Advanced tasks, at least 2 Challenge tasks and X1. Do not confuse the existence of task folders with completed acceptance evidence.

## Already applied work — preserve it
1. **I1 and I2:** existing IAM users, groups, policies, state and evidence are preserved. Confirm screenshots and remaining acceptance tests; do not recreate.
2. **I3:** capture successful validation, no-change plan, three role names and SSM temporary-credential expiry evidence. Then run the guarded I3 teardown after screenshots to stop EC2/NAT charges. Do not apply I3 again unless a reviewed plan proves a required change.
3. **I7:** contractor login removal and group removal are done. Finish the policy before/after diff and independent workload-role verification.

## Remaining Core tasks
4. **N1:** run CIDR overlap checker and record address/subnet plan; no AWS resources.
5. **N2:** deploy the three-AZ VPC and capture subnet/route-table/association evidence.
6. **N3:** although Advanced, Regional NAT is a dependency for private app egress and SSM in this lab. Run it in the same sitting as the N5 test; it is billable.
7. **N4:** deploy SG/NACL/Flow Logs controls and complete the reachability matrix once app/DB targets exist.
8. **N5:** create the SSM role/profile and named operator permissions. Attach the profile to the private app instance from C1, then test shell and DB port-forwarding while N3 NAT is active.
9. **C1, C2, C4:** implement and evidence the compute/backup tasks from the existing PDF task briefs. C1 supplies the app instance needed for the N5 end-to-end test.

## Advanced and Challenge
9. I4 needs a partner account; I5 uses the existing I2 developer identities; I6 must use a disposable instructor-sandbox contractor (never re-enable the I7-offboarded contractor); I8 uses instructor-provided broken fixtures.
10. N3 is billable Regional NAT; N6 changes a region-wide control and must be restored; N7 is billable and needs four VPCs/partner coordination; N8 audits IPv4 and adds outbound-only IPv6; N9 needs partner fault injection.

Build and validate one task at a time. Cost-bearing resources must be tested and torn down in the same sitting.
