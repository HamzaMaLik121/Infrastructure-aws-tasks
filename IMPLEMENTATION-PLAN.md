# IAM and Networking implementation plan

## Scope
This update completes the task-specific file sets for I4-I8 and N1-N9, fills reusable modules, and makes the existing I1/I2/I3 operational scripts safer without changing their Terraform resource definitions or state.

## Existing work preserved
- I1, I2 and I3 Terraform resource definitions and local Terraform state are not recreated.
- I2 README is promoted from the accidental `README copy.md` duplicate.
- I3 build script is changed to plan-only; I3 teardown now requires a destroy plan and explicit confirmation.
- I7 evidence reports are retained; review and offboarding scripts are read-only until an explicit confirmation.

## Dependencies and restrictions
- I4: partner AWS account and unique external ID required.
- I5: uses the existing I2 developer group and existing developer users; `tag-developers.sh` adds Squad principal tags without creating duplicate users.
- I6: use a disposable instructor-sandbox contractor identity, never the already-offboarded production contractor.
- I7: policy reduction requires a reviewed usage-based least-privilege JSON policy; role regression uses I3 tests.
- I8: broken fixtures are supplied by the instructor; never create intentionally broken IAM in the main account.
- N3: requires AWS provider >= 6.24 for Regional NAT Gateway and provisions three EIPs in manual mode; billable.
- N6: changes a region-wide account setting. Instructor approval, public-subnet exclusions and restoration are mandatory.
- N7: requires four existing VPCs, attachment subnets, route-table IDs, a private hosted zone, a tasks-api SG and partner coordination; TGW is billable.
- N9: requires partner-injected faults and may incur Reachability Analyzer charges.

## Execution
Run one task directory at a time. `build.sh` creates a plan only. Review it and manually apply. Never use one task's state for another task. Cost-bearing resources must be destroyed the same sitting after evidence capture.
