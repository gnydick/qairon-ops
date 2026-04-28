variable "service" {}
variable "failed_prefix" {}
variable "gameserver_dept" {}
variable "gameserver_role" {}
variable "application" {}
variable "stack" {}
variable "orgs" {
  type = set(string)
}
variable "tfstate_region" {}
variable "current_dd_api_key_version" {}