variable "global_maps" {
  type = map(map(string))
}
variable "global_strings" {}


variable "loggroup_name" {}
variable "failed_prefix" {}
variable "gameserver_dept" {}
variable "gameserver_role" {}
variable "region" {}
variable "org_id" {}
variable "orgs" {
  type = set(string)
}
variable "spoke_role" {}