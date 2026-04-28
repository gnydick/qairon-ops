variable "ga_listener_ports_from_to" {}
variable "azs" {
  type = set(string)
}
variable "tfstate_region" {}
variable "secrets" {
  type = set(string)
}