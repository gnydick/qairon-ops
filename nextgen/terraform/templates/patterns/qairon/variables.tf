variable "cluster_oidc_provider_arn" {}
variable "cluster_oidc_provider" {}
variable "region" {}
variable "serviceaccount" {}
variable "cluster_arn" {}

variable "rds_subnets" {
  type = set(string)
}
variable "vpc_id" {}
variable "rds_names" {
  type = set(string)
}
variable "aurora_engine_version" {}
variable "aurora_engine" {}
variable "aurora_instance_type" {}
variable "aurora_replica_count" {}


variable "rds_cluster_param_group_name" {}
variable "rds_param_group_name" {}
variable "enabled_cloudwatch_logs_exports" {
  type = set(string)
}

variable "sg_id" {}
variable "rds_port" {}
