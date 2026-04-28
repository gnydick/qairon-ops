variable "bucket_prefix" {}

variable "tags" {
  type = map(any)
}
variable "kms_arn" {}
variable "sse_algorithm" {}
variable "bucket_owner_role" {}



variable "owned" {
  type = bool
}

variable "access_logging" {
  type = bool
}
variable "versioning" {
  type = bool
}
