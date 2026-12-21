# Final AWS cleanup checklist

Before ending the assignment, inventory and remove only the lab resources owned by this project. The PDF specifically calls out:

- [ ] Load balancers and target groups.
- [ ] NAT gateways.
- [ ] Elastic IP addresses, whether attached or idle.
- [ ] Transit Gateways, attachments and peering connections.
- [ ] Extra VPCs created for N7.
- [ ] Auto Scaling groups, including warm/standby capacity.
- [ ] Test EBS volumes, snapshots and copies beyond the retention policy.
- [ ] Restore any account-level network control changed for N6.
- [ ] Remove test users, partner access and the contractor identity only after confirming the assignment's evidence and dependencies.
- [ ] Search for resources tagged `Project=bootcamp` and confirm the intended lab resources are gone.

**Region note:** the PDF names `ap-south-1` and `ap-southeast-1`. Existing I1 resources also live in `us-east-1`, so check it too. Do not delete unrelated production or ShopLite resources: filter by this assignment's tags, task names and Terraform states.
