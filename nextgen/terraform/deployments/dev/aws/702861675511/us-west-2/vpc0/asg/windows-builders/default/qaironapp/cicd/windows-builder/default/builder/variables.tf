variable "azs" {
  type = list(string)
}
variable "tfstate_region" {}
//variable "ami" {}
//variable "instance_type" {}
variable "key_name" {}
//variable "builders" {}



variable "builder_config" {
  type = map(string)
}

variable "builder_type" {}