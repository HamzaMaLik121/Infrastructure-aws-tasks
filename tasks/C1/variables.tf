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

variable "enforcement_role_name" {
  description = "Optional existing IAM role used for EC2 launches; attach the IMDSv2 deny policy to this role for server-side launch rejection."
  type        = string
  default     = null
  nullable    = true
}
