variable "tfstate_region" {}
variable "org_id" {}
variable "secrets" {
  type = set(string)
}
variable "serviceaccount" {}
variable "roles_to_trust" {
  type = set(string)
  default = []
}
variable "max_duration_seconds" {}