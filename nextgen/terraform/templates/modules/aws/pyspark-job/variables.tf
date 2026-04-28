variable "jobset_name" {}

variable "command" {}
variable "job_name" {}
variable "bookmark_option" {}
variable "execution_class" {}
variable "glue_version" {}
variable "number_of_workers" {}
variable "worker_type" {}
variable "timeout" {}
variable "max_retries" {}
variable "glue_type" {}
variable "default_arguments" {
  type = map(any)
}

variable "extra_py_files" {
  type = set(string)
}
variable "conf_files" {
  type = set(string)
}

variable "account_id" {}
variable "region" {}
variable "additional_role_arns" {
  type = set(string)
}
variable "jobset_bucket_names" {
  type = map(string)
}
variable "jobset_bucket_arns" {
  type = map(string)
}

variable "proxy_role_arn" {}
variable "proxy_role_name" {}
