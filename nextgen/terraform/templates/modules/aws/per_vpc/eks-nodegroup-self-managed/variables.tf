variable "nodegroup_config" {}
variable "cluster_name" {
  type        = string
  description = "The name of the EKS cluster"
}

variable "vpc_id" {
  type        = string
  description = "VPC ID for the EKS cluster"
}

variable "subnet_ids" {
  description = "A list of subnet IDs to launch resources in"
  type        = set(string)
}
variable "global_maps" {
  type = map(map(string))
}
variable "global_strings" {}
variable "security_group_ids" {}
variable "controlplane_sg_id" {}

variable "vpc_name" {}
