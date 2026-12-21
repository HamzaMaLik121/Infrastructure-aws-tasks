provider "aws" {
  region = var.aws_region
  default_tags {
    tags = {
      Project = var.project
      Owner   = var.owner
      Env     = var.environment
    }
  }
}

# Global Accelerator control-plane API is only in us-west-2; this alias is not a workload region.
provider "aws" {
  alias  = "global"
  region = "us-west-2"
  default_tags {
    tags = {
      Project = var.project
      Owner   = var.owner
      Env     = var.environment
    }
  }
}
