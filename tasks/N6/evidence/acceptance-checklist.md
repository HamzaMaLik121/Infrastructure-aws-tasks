# N6 acceptance checklist

## Before enabling BPA
- [ ] Capture original regional BPA options.
- [ ] Capture existing regional BPA exclusions.
- [ ] Confirm approved public ALB subnet IDs.
- [ ] Confirm the N6 test instance has a public IP, IGW route and open test port.
- [ ] Test and record the baseline paths.

## After enabling block-ingress
- [ ] N6 test instance with public IP and open security group is unreachable from the internet.
- [ ] Public ALB remains reachable over HTTPS.
- [ ] Private app instance retains IPv4 internet egress through NAT.
- [ ] App and database direct inbound paths are tested and recorded.
- [ ] Every path in bpa-path-matrix.csv has actual before/after results.
- [ ] Developer principal receives explicit denies for all tested BPA change actions.

## Restoration
- [ ] Original regional BPA mode restored exactly.
- [ ] Only exclusions created by this task are removed.
- [ ] Restored regional setting is verified.
- [ ] Temporary test fixture is removed after evidence collection.
- [ ] Evidence contains commands, outputs and explanations without credentials or tokens.

Do not mark an item complete until its evidence exists.
