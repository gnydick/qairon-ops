variable "azs" {
  type = list(string)
}
variable "tfstate_region" {}
//variable "ami" {}
//variable "instance_type" {}
variable "key_name" {}
//variable "builders" {}



variable "builder_config" {
  type = object({
    builders      = number,
    ami           = string,
    instance_type = string,
    volume_size = number,
    tags          = map(string)
  })
}

variable "builder_type" {}