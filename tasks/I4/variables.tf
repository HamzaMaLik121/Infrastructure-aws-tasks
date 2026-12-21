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

variable "vendor_account_id" {
  type        = string
  description = "Partner's 12-digit AWS account ID."
  validation {
    condition     = can(regex("^[0-9]{12}$", var.vendor_account_id))
    error_message = "vendor_account_id must be 12 digits."
  }
}
variable "external_id" {
  type        = string
  sensitive   = true
  description = "Unique random external ID agreed with partner; keep out of Git."
}
