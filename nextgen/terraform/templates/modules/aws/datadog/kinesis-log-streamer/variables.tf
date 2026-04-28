variable "global_maps" {
  type = map(map(string))
}
variable "global_strings" {}


variable "log_groups" {
  type = set(string)
}
variable "secret_id" {}
variable "failed_prefix" {}
variable "tags" {}
variable "log_tags" {}
variable "log_source" {}
