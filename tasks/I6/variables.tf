variable "aws_region" {
  type    = string
  default = "ap-south-1"
}
variable "owner" {
  type    = string
  default = "Hamza"
}
variable "project" {
  type    = string
  default = "bootcamp"
}
variable "environment" {
  type    = string
  default = "lab"
}
locals {
  common_tags = {
    Project = var.project
    Owner   = var.owner
    Env     = var.environment
  }
}

variable "contractor_username" {
  type        = string
  description = "Existing disposable instructor-sandbox contractor user; do not use the offboarded production contractor."
}

variable "workload_bucket_arn" {
  type        = string
  description = "Approved workload bucket ARN; boundary grants object access only within this bucket."
}
