variable "name" {}

variable "archive_path" {}
variable "runtime" {}
variable "handler" {}
variable "timeout" {}
variable "description" {}
variable "dd_api_key_secret" {}
variable "environment" {}
variable "memory_size" {}
variable "vpc_config" {
  type = object({
    security_group_ids = list(string)
    subnet_ids         = list(string)
  })
}