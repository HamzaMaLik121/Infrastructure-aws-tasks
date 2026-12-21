provider "aws" {
  region = var.aws_region
  default_tags {
    tags = {
      Project = var.project
      Owner   = var.owner
      Env     = var.env
      Task    = "I3"
    }
  }
}

data "aws_caller_identity" "current" {}
