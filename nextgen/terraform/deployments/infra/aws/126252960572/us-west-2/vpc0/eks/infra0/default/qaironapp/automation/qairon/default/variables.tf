variable "rds_names" {
  type = set(string)
}

variable "azs" {
  type = list(string)
}
variable "tfstate_region" {}

variable "nlb_arn" {}

variable "endpoint_service_principals" {
  type = list(string)
}


variable "ro_principal_identifiers" {
  type = list(string)
}
variable "serviceaccount" {}
variable "aurora_replica_count" {}
variable "aurora_instance_type" {}
variable "aurora_engine_version" {}
variable "aurora_engine" {}

variable "rds_port" {}
variable "rds_param_group_name" {}
variable "rds_cluster_param_group_name" {}
variable "enabled_cloudwatch_logs_exports" {}
