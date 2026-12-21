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

variable "private_zone_name" {
  type    = string
  default = "internal.bootcamp"
}

variable "dev_route_table_ids" {
  type        = list(string)
  description = "N2 private app route-table IDs. Populate after N2 is applied."
  default     = []
}

variable "tasks_api_port" {
  type        = number
  description = "Verified tasks-api listener port. Leave null until confirmed."
  default     = null
  nullable    = true

  validation {
    condition     = var.tasks_api_port == null || (var.tasks_api_port >= 1 && var.tasks_api_port <= 65535)
    error_message = "tasks_api_port must be null or a valid TCP port from 1 to 65535."
  }
}

variable "tasks_api_private_endpoint" {
  type        = string
  description = "Private endpoint DNS name for the deployed tasks-api. Leave null until deployed."
  default     = null
  nullable    = true
}

variable "shared_monitoring_endpoint" {
  type        = string
  description = "Private monitoring endpoint DNS name. Leave null until deployed."
  default     = null
  nullable    = true
}
