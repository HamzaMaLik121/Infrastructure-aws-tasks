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

variable "enable_app_ipv6" {
  description = "Enable IPv6 addressing on the three application subnets."
  type        = bool
  default     = false
}

variable "vpc_ipv6_cidr" {
  description = "Amazon-assigned IPv6 CIDR returned by the N8 task."
  type        = string
  default     = null
  nullable    = true

  validation {
    condition = (
      var.vpc_ipv6_cidr == null ||
      can(cidrhost(var.vpc_ipv6_cidr, 0))
    )
    error_message = "vpc_ipv6_cidr must be a valid IPv6 CIDR."
  }
}

locals {
  common_tags = {
    Project = var.project
    Owner   = var.owner
    Env     = var.environment
  }
}
