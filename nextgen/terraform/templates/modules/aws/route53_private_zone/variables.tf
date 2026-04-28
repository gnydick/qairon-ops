variable "zone" {}
variable "tier" {}
variable "extra_tags" {
  default = {}
  type = map(string)
}
variable "vpc_id" {}
variable "region" {}
