variable "zone" {}
variable "vpc_id" {}
variable "region" {}
variable "ns_records" {
  type = map(map(list(string)))
}
