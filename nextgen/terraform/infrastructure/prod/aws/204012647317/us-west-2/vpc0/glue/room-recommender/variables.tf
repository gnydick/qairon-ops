variable "execution_class" {}
variable "glue_version" {}
variable "job_name" {}
variable "max_retries" {}
variable "number_of_workers" {}
variable "timeout" {}
variable "worker_type" {}
variable "command" {}
variable "bookmark_option" {}
variable "additional_python_modules" {}
variable "glue_type" {}
variable "jobs" {
  type = set(string)
}
variable "tfstate_region" {}
