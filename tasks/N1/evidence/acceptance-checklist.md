# N1 acceptance checklist

- [ ] All eight planned VPCs are listed in `network-plan.csv`.
- [ ] Office and partner networks are listed.
- [ ] Every VPC and external network range is non-overlapping.
- [ ] Mumbai dev has three AZs and public, app and database subnets in each AZ.
- [ ] AWS's five reserved IPv4 addresses are deducted from subnet capacity.
- [ ] Each app subnet provides at least 2,000 usable IPv4 addresses.
- [ ] The overlap checker passes all pairwise network comparisons.
- [ ] Growth can use additional subnets within reserved VPC /16 blocks without renumbering.

Run `./build.sh` and retain `evidence/cidr-overlap-check.txt` as repeatable
design-validation evidence. Deployment evidence is not applicable to this
IPAM-only task.
