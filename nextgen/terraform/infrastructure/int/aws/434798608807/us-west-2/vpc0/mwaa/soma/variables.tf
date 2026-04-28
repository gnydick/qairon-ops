variable "tfstate_region" {}
variable "name" {}
variable "dag_s3_path" {}
variable "webserver_access_mode" {}
variable "environment_class" {}
variable "airflow_version" {}
variable "weekly_maintenance_window_start" {}
variable "schedulers" {}
variable "requirements_s3_path" {}
variable "min_workers" {}
variable "max_workers" {}

variable "alert_email" {}
variable "info_email"  {}
variable "sla_emails" {}

variable "artifactory_url" {}
variable "eks_url" {}
variable "prometheus_url" {}
variable "metastore_thrift_url" {}
