variable "tfstate_region" {}

variable "primary_additional_sg_groups" {
  type = set(string)
}
variable "secondary_additional_sg_groups" {
  type = set(string)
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
variable "ec2_autoscaling_role_permissions_boundary" {}
variable "ec2_role_permissions_boundary" {}
variable "emr_role_permissions_boundary" {}
variable "auto_termination_idle_timeout" {}
variable "kerberos_enabled" {}
variable "kerberos_config" {}
