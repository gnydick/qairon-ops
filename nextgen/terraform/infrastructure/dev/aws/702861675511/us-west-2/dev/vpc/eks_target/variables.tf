variable "vpc_id" {}
variable "eks_config" {
  type = object({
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
  })
}
variable "subnet_mapping" {
  type = map(string)
}
variable "nodegroup_configs" {
  type = map(object({
    bootstrap_arguments         = string,
    key_name                    = string,
    custom_ami                  = string,
    node_labels                 = map(string),
    taints                      = list(any),
    name                        = string,
    min_size                    = number,
    max_size                    = number,
    cluster_version             = string,
    desired_size                = number,
    instance_type               = string,
    ebs_size                    = number,
    ebs_type                    = string,
    block_device_name           = string,
    associate_public_ip_address = bool,
    monitoring                  = bool,
    reservation_type            = string,
    tags                        = map(any)
  }))
}


variable "azs" {
  type = list(string)
}

variable "public_subnet_ids" {
  type = map(list(string))
}
variable "private_subnet_ids" {
  type = map(list(string))
}

variable "global_maps" {
  type = map(map(string))
}
variable "global_strings" {}
variable "region" {}
variable "shared_sg_id" {}
variable "additional_control_subnets" {
  type = set(string)
}


variable "paths" {}
variable "base" {}
variable "environment" {}
variable "vpc_name" {}

variable "private_subnets" {
  type = map(list(string))
}
