variable "tfstate_region" {}
variable "public_domain_names" {
  type = set(string)
}
variable "private_domain_names" {
  type = set(string)
}