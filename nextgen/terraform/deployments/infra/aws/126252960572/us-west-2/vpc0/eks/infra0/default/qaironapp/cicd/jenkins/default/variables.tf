variable "tfstate_region" {}

variable "ro_principal_identifiers" {
  type = list(string)
}

variable "secrets" {
  type = set(string)
}

