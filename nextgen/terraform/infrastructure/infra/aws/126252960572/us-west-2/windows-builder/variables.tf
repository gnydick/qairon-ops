variable "role_name" {}
variable "tfstate_region" {}
variable "secret_arns" {
  type = set(string)
}
variable "secrets" {
  type = set(string)
}