variable "zone_id" {}
variable "type" {}
variable "name" {}
variable "records" {
  type = set(string)
}
variable "ttl" {}
