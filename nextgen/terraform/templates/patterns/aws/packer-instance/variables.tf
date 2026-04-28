variable "policy" {}
variable "name" {}
variable "assume_role_policy" {}
variable "region" {}
variable "account_id" {}
variable "role_name" {}
variable "secrets" {
  type = set(string)
}