variable "vpc_config" {
  type = object({
    name                 = string,
    enable_dns_support   = bool,
    enable_dns_hostnames = bool,
    cidr                 = string
  })
}




variable "extra_subnet_tags" {
  type = map(map(string))
}

variable "global_maps" {
  type = map(map(string))
}
variable "global_strings" {}

variable "azs" {
  type = list(string)
}

variable "public_subnets" {
  type = map(list(string))
}

variable "private_subnets" {
  type = map(list(string))
}

variable "vpc_admin_secrets" {
  type = set(string)
}

variable "vpc_admin_role_arn" {}
variable "region" {}