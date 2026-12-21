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

variable "vpc_name_tag" {
  type    = string
  default = "N2-mumbai-dev"
}
variable "test_subnet_cidr" {
  type    = string
  default = "10.0.3.0/24"
}
