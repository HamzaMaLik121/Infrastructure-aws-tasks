variable "name" { type = string }
variable "cidr_block" { type = string }
variable "azs" {
  type = list(string)
  validation {
    condition     = length(var.azs) == 3
    error_message = "Provide exactly three AZ names."
  }
}
variable "public_subnet_cidrs" {
  type = list(string)
  validation {
    condition     = length(var.public_subnet_cidrs) == 3
    error_message = "Provide three public subnet CIDRs."
  }
}
variable "app_subnet_cidrs" {
  type = list(string)
  validation {
    condition     = length(var.app_subnet_cidrs) == 3
    error_message = "Provide three app subnet CIDRs."
  }
}
variable "database_subnet_cidrs" {
  type = list(string)
  validation {
    condition     = length(var.database_subnet_cidrs) == 3
    error_message = "Provide three database subnet CIDRs."
  }
}
variable "tags" {
  type    = map(string)
  default = {}
}
