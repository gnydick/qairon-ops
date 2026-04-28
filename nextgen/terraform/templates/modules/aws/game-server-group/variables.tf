variable "min_size" {}
variable "max_size" {}
variable "game_server_group_name" {}
variable "instance_defs" {}
variable "subnet_ids" {
  type = set(string)
}
variable "key_pair_name" {}
variable "cluster_name" {}
variable "regional_tags" {}

variable "instance_volume_size" {}
variable "kms_key_arn" {}
variable "vpc_security_group_ids" {
  type = set(string)
}
variable "vpc_id" {}
variable "name" {}
variable "kube_extra_args" {}
variable "scaling_policy_pct_utilized" {}
variable "org_id" {}