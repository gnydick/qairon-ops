variable "azs" {
  type = list(string)
}
variable "tfstate_region" {}

variable "name" {}


variable "swarm_root_volume_size" {}

variable "swarm_instance_type" {}

variable "p4d_instance_type" {}

variable "notification_email" {}
variable "metadata_volume_size" {}
variable "log_volume_size" {}
variable "key_pair_name" {}
variable "enable_swarm" {}
variable "enable_backups" {}

variable "depot_volume_size" {}
variable "case_sensitivity" {}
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


variable "access_cidrs" {
  type = set(string)
}

variable "ssh_access_cidrs" {
  type = set(string)
}