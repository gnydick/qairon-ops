variable "zone_id" {}
variable "tfstate_region" {}
variable "vpc_ids" {
  type = set(string)
}
