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


variable "steps" {
  type = list(object({
    name              = string
    action_on_failure = string
    hadoop_jar_step   = object({
      args       = set(string)
      jar        = string
      main_class = string
      properties = map(string)
    })
  }))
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


variable "emr_shared_set" {}
variable "tfstate_region" {}





variable "private_domain" {}
variable "az_index" {}
variable "secret_role_arn" {}
variable "secrets" { type = set(string)}
