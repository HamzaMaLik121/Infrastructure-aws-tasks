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

variable "operator_usernames" {
  type    = list(string)
  default = ["developer-01", "developer-02", "developer-03", "developer-04"]
}

variable "app_role_tag" {
  type        = string
  default     = "app"
  description = "EC2 tag Role value used to scope Session Manager targets."
}
