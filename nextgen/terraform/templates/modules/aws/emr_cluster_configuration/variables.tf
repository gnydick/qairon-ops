
#variable "name" { type = string }
#variable "termination_protection" { type = bool }
#variable "keep_job_flow_alive_when_no_steps" { type = bool }
#variable "step_concurrency_level" { type = number }
#variable "ebs_root_volume_size" { type = number }
#variable "custom_ami_id" { type = string }
#variable "visible_to_all_users" { type = bool }
#variable "scale_down_behavior" { type = string }
#variable "additional_info" { type = string }
#variable "configurations_json" { type = string }
#variable "subnet_id" { type = string }
#variable "slave_allowed_cidr_blocks" { type = set(string) }
#variable "master_allowed_cidr_blocks" { type = set(string) }
#variable "release_label" { type = string }
#variable "key_name" { type = string }
#variable "security_configuration" { type = string }
#variable "slave_allowed_security_groups" { type = set(string) }
#variable "master_allowed_security_groups" { type = set(string) }



variable "master_inst_config" {
  type = object({
    instance_count     = number
    instance_type      = string
    name               = string
    autoscaling_policy = string
  })
}

variable "core_inst_config" {
  type = object({
    instance_count     = number
    instance_type      = string
    name               = string
    autoscaling_policy = string
  })
}

variable "task_inst_config" {
  type = object({
    instance_count     = number
    instance_type      = string
    name               = string
    autoscaling_policy = string
  })
}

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

variable "vpc_id" {
  type = string
}








variable "bootstrap_actions" {
  type = list(object({
    path = string
    name = string
    args = set(string)
  }))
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
      args       = list(string)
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
variable "shared_key" {}

variable "ec2_attr_config" {
  type = object({
    key_name                          = string
    subnet_id                         = string
    additional_master_security_groups = set(string)
    additional_slave_security_groups  = set(string)
  })
}
variable "shared_hive_master_sg" {}
variable "shared_hive_slave_sg" {}


variable "cluster_config" {
  type = object({
    applications                      = set(string)
    termination_protection            = bool
    keep_job_flow_alive_when_no_steps = bool
    step_concurrency_level            = number
    ebs_root_volume_size              = number
    custom_ami_id                     = string
    visible_to_all_users              = bool
    scale_down_behavior               = string
    additional_info                   = string
    #    https://docs.aws.amazon.com/emr/latest/ReleaseGuide/emr-configure-apps.html
    configurations_json               = string
    subnet_id                         = string
    slave_allowed_cidr_blocks         = set(string)
    master_allowed_cidr_blocks        = set(string)
    release_label                     = string
    key_name                          = string
    slave_allowed_security_groups     = set(string)
    master_allowed_security_groups    = set(string)
  })
}


variable "dns_config" {
  type = object({
    zone_id = string
    type    = string
    ttl     = number
  })
}

variable "aws_partition" {}
variable "tfstate_region" {}
variable "base_key" {}
variable "runtime_bucket_name" {}
variable "log_bucket_name" {}


variable "cluster_name" {}
variable "application_classifications" { type = set(string)}
