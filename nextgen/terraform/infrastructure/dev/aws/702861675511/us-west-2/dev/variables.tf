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

variable "nodegroup_configs" {
  type = map(map(map(object({
    bootstrap_arguments         = string,
    key_name                    = string,
    custom_ami                  = string,
    node_labels                 = map(string),
    taints                 = list(any),
    cluster_version             = string,
    name                        = string,
    min_size                    = number,
    max_size                    = number,
    desired_size                = number,
    instance_type               = string,
    ebs_size                    = number,
    ebs_type                    = string,
    block_device_name           = string,
    associate_public_ip_address = bool,
    monitoring                  = bool,
    reservation_type            = string,
    tags                        = map(any)
  }))))
}



variable "subnet_mapping" {
  type = map(string)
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


variable "vpc_admin_secrets" {
  type = set(string)
}

variable "vpc_admin_role_arn" {}

variable "additional_control_classes" {
  type = set(string)
}
