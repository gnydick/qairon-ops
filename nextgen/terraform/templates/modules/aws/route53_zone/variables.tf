variable "zone" {}
variable "tier" {}
variable "extra_tags" {
  default = {}
  type = map(string)
}