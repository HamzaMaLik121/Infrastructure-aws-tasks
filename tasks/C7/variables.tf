variable "aws_region" {
  description = "AWS region. PDF default is ap-south-1."
  type        = string
  default     = "ap-south-1"
}

variable "project" {
  type    = string
  default = "bootcamp"
}

variable "owner" {
  type    = string
  default = "Hamza"
}

variable "environment" {
  type    = string
  default = "lab"
}
