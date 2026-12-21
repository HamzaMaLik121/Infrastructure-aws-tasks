# VPC module

Creates one VPC with three AZs, three public /24 subnets, three private app subnets and three isolated database subnets. Only the public route table receives a default route to the Internet Gateway. App and database route tables remain local-only; N3 can add NAT routes to app tables.

Example:

```hcl
module "vpc" {
  source               = "../../modules/vpc"
  name                 = "app-dev"
  cidr_block           = "10.0.0.0/16"
  azs                  = ["ap-south-1a", "ap-south-1b", "ap-south-1c"]
  public_subnet_cidrs  = ["10.0.0.0/24", "10.0.1.0/24", "10.0.2.0/24"]
  app_subnet_cidrs     = ["10.0.16.0/20", "10.0.32.0/20", "10.0.48.0/20"]
  database_subnet_cidrs = ["10.0.64.0/24", "10.0.65.0/24", "10.0.66.0/24"]
  tags = { Project = "bootcamp", Owner = "Hamza", Env = "lab" }
}
```

Outputs: VPC ID, IGW ID, public/app/database subnet IDs and app/database route-table IDs. The caller must ensure all CIDRs are non-overlapping and AZ names are available in the selected account/region.
