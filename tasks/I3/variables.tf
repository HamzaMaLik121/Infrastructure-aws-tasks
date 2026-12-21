variable "aws_region" {
  description = "AWS region"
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

variable "env" {
  type    = string
  default = "lab"
}
