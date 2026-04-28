variable "azs" {
  type = list(string)
}
variable "tfstate_region" {}
variable "secrets" {
  type = set(string)
}
