variable "aws_region" {
  description = "Primary course region."
  type        = string
  default     = "ap-south-1"
}

variable "assignment_username" {
  description = "Existing named admin identity used for the CTO role in this lab."
  type        = string
  default     = "assignment"
}

variable "developer_usernames" {
  description = "Four IAM usernames for the developer team."
  type        = list(string)
  default     = ["developer-01", "developer-02", "developer-03", "developer-04"]
  validation {
    condition     = length(var.developer_usernames) == 4 && length(distinct(var.developer_usernames)) == 4
    error_message = "Provide exactly four unique developer usernames."
  }
}

variable "contractor_username" {
  type        = string
  description = "Six-month DevOps contractor IAM username."
  default     = "devops-contractor"
}

variable "finance_username" {
  type        = string
  description = "Finance manager IAM username."
  default     = "finance-manager"
}

variable "auditor_usernames" {
  type        = list(string)
  description = "Two external auditor IAM usernames."
  default     = ["auditor-01", "auditor-02"]
  validation {
    condition     = length(var.auditor_usernames) == 2 && length(distinct(var.auditor_usernames)) == 2
    error_message = "Provide exactly two unique auditor usernames."
  }
}

variable "contractor_active" {
  description = "Set true only while the DevOps contractor is active. I7 offboarding sets this to false so Terraform does not re-add the offboarded user to I2-DevOps-Contractor."
  type        = bool
  default     = false
}

variable "owner_tag" {
  description = "Owner tag value required by the course."
  type        = string
  default     = "Hamza"
}
