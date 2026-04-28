
variable "name" {}

variable "webserver_access_mode" {}
variable "airflow_configuration_options" {
  type=map(string)
}
variable "environment_class" {}
variable "airflow_version" {}
variable "weekly_maintenance_window_start" {}
variable "schedulers" {}
variable "requirements_local_file" {}
variable "startup_script_content" {}

variable "min_workers" {}
variable "max_workers" {}
variable "subnet_ids" {
  type=set(string)
}
variable "additional_security_group_ids" {
  type=set(string)
}
variable "vpc_id" {}
variable "account_id" {}
variable "region" {}
variable "shared_warehouse_bucket_arn" {}
