variable "role_name" {}
variable "tfstate_region" {}

variable "license_configuration_count" {
  type = number
}

variable "secrets" {
  type = set(string)
}
