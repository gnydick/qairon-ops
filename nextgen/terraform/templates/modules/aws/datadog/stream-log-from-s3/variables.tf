
variable "stream_name" {}
variable "secrets" {
  type = set(string)
}
variable "role_arn" {}

variable "dd_tags" {}

variable "bucket" {}
variable "function_filter_prefix" {}