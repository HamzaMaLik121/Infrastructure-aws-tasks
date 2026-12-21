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

variable "benchmark_subnet_id" {
  description = "Optional subnet ID for a temporary fio benchmark host in the same AZ as the test volumes."
  type        = string
  default     = null
  nullable    = true
}
variable "benchmark_instance_type" {
  description = "Use an EBS-capable instance sized for the benchmark; terminate immediately after evidence capture."
  type        = string
  default     = "r6i.2xlarge"
}
