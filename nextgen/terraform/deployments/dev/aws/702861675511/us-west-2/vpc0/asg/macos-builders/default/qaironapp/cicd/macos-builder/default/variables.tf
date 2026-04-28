variable "azs" {
  type = list(string)
}
variable "tfstate_region" {}
variable "availability_zone" {}

variable "builder_name_prefix" {}
variable "builders_amount" {}

variable "ami" {}
variable "key_name" {}

variable "secrets" {
  type = set(string)
}

#TODO: temporary, should be removed after implementation of the node self-registration
variable "enable_jenkins_node_secrets" {
  type = bool
}