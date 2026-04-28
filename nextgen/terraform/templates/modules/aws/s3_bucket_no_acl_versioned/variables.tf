variable "bucket_prefix" {}

variable "tags" {
  type = map(any)
}

variable "sse_algorithm" {}
variable "bucket_owner_role" {}

