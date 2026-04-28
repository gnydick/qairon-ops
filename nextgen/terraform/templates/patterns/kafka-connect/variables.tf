variable "cluster_oidc_provider_arn" {}
variable "cluster_oidc_provider" {}
variable "max_session_duration" {}
variable "region" {}
variable "secrets" {
  type = list(string)
}
variable "service_account" {}
variable "roles_to_trust" {
  type = set(string)
  default = []
}