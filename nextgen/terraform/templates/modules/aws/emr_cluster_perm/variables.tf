variable "remote-statev2-vpc" {}
variable "remote-statev2-route53" {}
variable "remote-statev2-shared" {}
variable "tfstate_region" {}

variable "ec2_autoscaling_role_permissions_boundary" {}
variable "ec2_role_permissions_boundary" {}
variable "emr_role_permissions_boundary" {}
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

variable "bootstrap_actions" {
  type = list(object({
    path = string
    name = string
    args = set(string)
  }))
}
variable "shared_key" {}
variable "auto_termination_idle_timeout" {
  type = string
}



variable "cluster_config" {
  type = object({
    additional_info                   = string
    applications                      = set(string)
    custom_ami_id                     = string
    ebs_root_volume_size              = number
    keep_job_flow_alive_when_no_steps = bool
    key_name                          = string
    release_label                     = string
    log_uri                           = string
    scale_down_behavior               = string
    step_concurrency_level            = number
    subnet_id                         = string
    termination_protection            = bool
    visible_to_all_users              = bool
    managed_service_security_group    = string
    managed_master_service_group      = string
    managed_slave_service_group       = string
  })
}

variable "cluster_name" {}
variable "configurations_json" {}


variable "ec2_attr_config" {
  type = object({
    additional_master_security_groups = set(string)
    additional_slave_security_groups  = set(string)
    key_name                          = string
    subnet_id                         = string
  })
}

variable "kerberos_enabled" {
  type = bool
}

variable "master_inst_config" {
  type = object({
    instance_count     = number
    instance_type      = string
    name               = string
    autoscaling_policy = string
    ebs_optimized      = bool
  })
}

variable "core_inst_config" {
  type = object({
    instance_count     = number
    instance_type      = string
    name               = string
    autoscaling_policy = string
    ebs_optimized      = bool
  })
}
variable "task_inst_config" {
  type = object({
    instance_count     = number
    instance_type      = string
    name               = string
    autoscaling_policy = string
    ebs_optimized      = bool
  })
}

variable "steps" {
  type = list(object({
    name              = string
    action_on_failure = string
    hadoop_jar_step   = object({
      args       = list(string)
      jar        = string
      main_class = string
      properties = map(string)
    })
  }))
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
variable "private_zone_id" {}

variable "tags" {
  type = map(string)
}
