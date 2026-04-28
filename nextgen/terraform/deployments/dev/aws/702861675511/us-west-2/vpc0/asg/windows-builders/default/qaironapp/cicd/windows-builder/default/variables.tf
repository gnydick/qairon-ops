variable "azs" {
  type = list(string)
}
variable "tfstate_region" {}

variable "key_name" {}

variable "secrets" {
  type = set(string)
}

variable "builder_configs" {
  type = map(map(string))
}

variable "builder_types" {
  type = set(string)
}