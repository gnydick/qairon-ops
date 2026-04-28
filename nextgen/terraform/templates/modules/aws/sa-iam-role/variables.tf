variable "cluster_oidc_provider_arn" {}
variable "cluster_oidc_provider" {}
variable "sa" {}
variable "role_name" {}
variable "roles_to_trust" {
  type = set(string)
  default = []
}