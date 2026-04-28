
variable "configuration_names" {
  type=set(string)
}
variable "domain_name" {}
variable "tfstate_region" {}
variable "configuration_to_domain" {
  type = map(string)
}
