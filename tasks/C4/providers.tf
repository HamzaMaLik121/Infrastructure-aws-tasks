provider "aws" {
  region = var.aws_region
  default_tags {
    tags = { Project = var.project, Owner = var.owner, Env = var.environment }
  }
}
provider "aws" {
  alias  = "dr"
  region = "ap-southeast-1"
  default_tags {
    tags = { Project = var.project, Owner = var.owner, Env = var.environment, Purpose = "C4-cross-region-backup" }
  }
}
