variable "fleet_configs" {
  type = map(map(string))
}


variable "tfstate_region" {}

variable "fleets" {
  type = set(string)
}