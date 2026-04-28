variable "auto_termination_idle_timeout" {
  type = string
}
variable "aws_partition" {}
variable "bootstrap_action" {
  type = list(object({
    path = string
    name = string
    args = set(string)
  }))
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


variable "emr_shared_set" {}


variable "kms_key_alias_name" {}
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
variable "runtime_bucket_name" {}
variable "logging_bucket_name" {}
variable "data_bucket_name" {}
variable "shared_key" {}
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


variable "tfstate_region" {}
variable "vpc_id" {
  type = string
}

variable "account_id" {}
variable "additional_master_sg_ids" {
  type = set(string)
}
variable "additional_slave_sg_ids" {
  type = set(string)
}
variable "service_access_sg_id" {}
variable "route53_zone_id" {}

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
