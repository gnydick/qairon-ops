variable "vpc_id" {}
variable "domain_name" {}
variable "engine_version" {}
variable "access_policy" {}
variable "ebs_enabled" {}
variable "volume_size" {}
variable "volume_type" {}

variable "private_subnets_ids" {
  type = set(string)
}

variable "allowed_cidr_blocks_ingress" {
  type        = set(string)
  description = "List of CIDR blocks that are allowed ingress to the cluster's Security Group created in the module"
}

variable "tags" {
  description = "A map of tags to add to RDS instance"
  type        = map(string)
}

variable "cluster_config" {
  type = object({
    instance_type            = string
    instance_count           = number
    dedicated_master_enabled = bool
    dedicated_master_type    = string
    dedicated_master_count   = number
  })
}