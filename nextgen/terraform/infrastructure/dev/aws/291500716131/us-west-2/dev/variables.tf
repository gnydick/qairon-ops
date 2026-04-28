variable "azs" {
  type = set(string)
}


variable "vpc_configs" {
  type = map(object({
    name                 = string,
    enable_dns_support   = bool,
    enable_dns_hostnames = bool,
    cidr                 = string
  }))
}






variable "k8s_tags" {
  type = map(map(map(string)))
}

variable "public_subnets" {
  type = map(map(list(string)))
}
variable "private_subnets" {
  type = map(map(list(string)))
}


variable "subnet_mapping" {
  type = map(string)
}

variable "vpc_admin_secrets" {
  type = set(string)
}
