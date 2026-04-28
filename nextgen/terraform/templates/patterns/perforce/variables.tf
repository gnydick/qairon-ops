variable "global_maps" {
  type = map(map(string))
}
variable "global_strings" {}
variable "access_cidrs" {
  type = set(string)
}

variable "ssh_access_cidrs" {
  type = set(string)
}

variable "case_sensitivity" {}

variable "depot_volume_size" {}

variable "enable_backups" {}
variable "enable_swarm" {}
variable "environment" {}
variable "key_pair_name" {}
variable "log_volume_size" {}
variable "metadata_volume_size" {}
variable "notification_email" {}
variable "p4d_instance_type" {}
variable "p4d_public_subnet0" {}
variable "p4d_public_subnet0id" {}
variable "swarm_instance_type" {}

variable "swarm_root_volume_size" {}
variable "vpc_cidr" {}
variable "name" {}

variable "vpc_id" {}
variable "region" {}

variable "volumes" {
  type = map(map(object({
    volume_size = number,
    throughput  = number,
    iops        = number,
    volume_type = string,
    encrypted = bool,
    device_name = string
  })))
}
