variable "name" {}
variable "email" {}
variable "role" {}

variable "account_tags" {
  type = map(string)
}
variable "parent_id" {}