variable "vpc_config" {
  type = object({
    name                 = string,
    enable_dns_support   = bool,
    enable_dns_hostnames = bool,
    cidr                 = string
  })
}

variable "nodegroup_configs" {
  type = map(map(map(object({
    bootstrap_arguments         = string,
    key_name                    = string,
    custom_ami                  = string,
    node_labels                 = map(string),
    taints                      = list(any),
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


variable "eks_configs" {
  type = map(map(object({
    cluster_name                         = string,
    cluster_enabled_log_types            = list(string),
    eks_version                          = string,
    cluster_endpoint_private_access      = bool,
    cluster_endpoint_public_access       = bool,
    cluster_endpoint_public_access_cidrs = list(string),
    cluster_create_timeout               = string,
    cluster_delete_timeout               = string,
    cluster_log_retention_in_days        = number,
    cluster_egress_cidrs                 = list(string),
    eks_cp_subnet_name                   = string,
    enable_ebs_csi_driver                = bool,
    cni_version                          = string,
    kube_proxy_version                   = string,
    coredns_version                      = string,
    aws_ebs_csi_driver_version           = string,
    tags                                 = map(string)
  })))
}

variable "k8s_tags" {
  type = map(map(string))
}
variable "subnet_mapping" {
  type = map(string)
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
variable "additional_control_classes" {
  type = set(string)
}


variable "paths" {}
variable "base" {}
variable "environment" {}
