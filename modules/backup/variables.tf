variable "name" { type = string }
variable "schedule_expression" {
  type    = string
  default = "cron(0 2 * * ? *)"
}
variable "delete_after_days" {
  type    = number
  default = 28
}
variable "copy_destination_vault_arn" {
  type    = string
  default = null
}
variable "selection_tag_key" {
  type    = string
  default = "Project"
}
variable "selection_tag_value" {
  type    = string
  default = "bootcamp"
}
variable "tags" {
  type    = map(string)
  default = {}
}
