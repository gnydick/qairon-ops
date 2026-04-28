variable "azs" {
  type = list(string)
}
variable "tfstate_region" {}

variable "key_name" {}

variable "secrets" {
  type = set(string)
}

variable "builder_configs" {
  type = map(object({
    builders = number,
    ami = string,
    instance_type = string,
    volume_size = number,
    tags = map(string)
  }))
}

variable "builder_types" {
  type = set(string)
}