variable "bucket_prefix" {}

variable "tags" {
  type = map(any)
}
variable "kms_arn" {}
variable "sse_algorithm" {}
variable "bucket_owner_role" {}
variable "environment" {}


variable "owned" {
  type = bool
}
