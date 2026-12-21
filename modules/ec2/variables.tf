variable "name" { type = string }
variable "ami_id" { type = string }
variable "instance_type" {
  type    = string
  default = "t3.micro"
}
variable "subnet_id" { type = string }
variable "security_group_ids" { type = list(string) }
variable "instance_profile_name" {
  type    = string
  default = null
}
variable "user_data" {
  type    = string
  default = null
}
variable "tags" {
  type    = map(string)
  default = {}
}
