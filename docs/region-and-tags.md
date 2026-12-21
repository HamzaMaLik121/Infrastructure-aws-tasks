# Region and tagging decisions

- PDF default: `ap-south-1`; use `ap-southeast-1` only for tasks that explicitly require a second region.
- All non-applied tasks default to `ap-south-1`. Existing I1 resources stay in `us-east-1` because I1 is already applied and a region change would replace live resources.
- Global Accelerator uses an `aws.global` provider alias in `us-west-2`, because that is the only control-plane endpoint for Global Accelerator. It is not a workload region.
- New resources: `Project=bootcamp`, `Owner=Hamza`, `Env=lab`.
- VPC endpoints and PrivateLink are out of scope. Private subnet IPv4 egress uses NAT as stated in the PDF.
