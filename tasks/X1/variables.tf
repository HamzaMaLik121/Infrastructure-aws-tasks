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

variable "db_password" {
  description = "Set a unique lab-only PostgreSQL password via TF_VAR_db_password; never commit it."
  type        = string
  sensitive   = true
}

variable "certificate_arn" {
  description = "ACM certificate ARN for HTTPS. Supply a validated certificate to meet C8/X1 HTTPS criteria."
  type        = string
  default     = null
  nullable    = true
}
