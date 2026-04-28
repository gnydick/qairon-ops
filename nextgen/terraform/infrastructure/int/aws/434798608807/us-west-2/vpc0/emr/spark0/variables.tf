variable "master_ebs_configs" {
  type = object({
    iops                 = number
    size                 = number
    type                 = string
    throughput           = number
    volumes_per_instance = number
  })
}

variable "core_ebs_configs" {
  type = object({
    iops                 = number
    size                 = number
    type                 = string
    throughput           = number
    volumes_per_instance = number
  })
}

variable "task_ebs_configs" {
  type = object({
    iops                 = number
    size                 = number
    type                 = string
    throughput           = number
    volumes_per_instance = number
  })
}

variable "kerberos_enabled" {
  type = bool
}

variable "kerberos_config" {
  type = object({
    ad_domain_join_password              = string
    ad_domain_join_user                  = string
    cross_realm_trust_principal_password = string
    kdc_admin_password                   = string
    realm                                = string

  })
}

variable "emr_role_permissions_boundary" {
  type = string
}

variable "ec2_role_permissions_boundary" {
  type = string
}

variable "ec2_autoscaling_role_permissions_boundary" {
  type = string
}

variable "auto_termination_idle_timeout" {
  type = string
}


variable "tfstate_region" {}
variable "az_index" {}

variable "target_protocol" {}
