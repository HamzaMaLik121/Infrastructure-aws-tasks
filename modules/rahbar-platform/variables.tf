variable "name" {
  type = string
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
variable "vpc_cidr" {
  type    = string
  default = "10.50.0.0/16"
}
variable "certificate_arn" {
  type        = string
  default     = null
  nullable    = true
  description = "ACM certificate ARN. Required to enable HTTPS redirect/listener."
}
variable "db_instance_class" {
  type    = string
  default = "db.t4g.micro"
}
variable "db_name" {
  type    = string
  default = "rahbar"
}
variable "db_username" {
  type    = string
  default = "rahbar_admin"
}
variable "db_password" {
  type      = string
  sensitive = true
  default   = null
  nullable  = true
}
variable "stable_desired" {
  type    = number
  default = 2
}
variable "canary_desired" {
  type    = number
  default = 1
}
variable "canary_weight" {
  type    = number
  default = 10
  validation {
    condition     = var.canary_weight >= 0 && var.canary_weight <= 50
    error_message = "canary_weight must be between 0 and 50."
  }
}
variable "enable_database" {
  type    = bool
  default = true
}
variable "instance_type" {
  type    = string
  default = "t3.micro"
}
variable "log_retention_days" {
  type    = number
  default = 30
}
variable "enable_global_accelerator" {
  type    = bool
  default = false
}
variable "enable_auto_rollback" {
  type    = bool
  default = false
}

variable "simulate_bad_canary" {
  type    = bool
  default = false
}

variable "shared_vpc_id" {
  type        = string
  default     = null
  nullable    = true
  description = "Reuse this existing VPC instead of creating one (for account VPC limits)."
}

variable "shared_subnet_base_cidr" {
  type        = string
  default     = null
  nullable    = true
  description = "A /20 block inside the shared VPC for this task's public, app and database subnets."
}
