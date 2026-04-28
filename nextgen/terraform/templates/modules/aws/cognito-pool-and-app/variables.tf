variable "user_pool_name" {}
variable "ident_pool_name" {}
variable "sso_iam_provider" {}
variable "slo_redirect_url" {}
variable "sso_redirect_url" {}
variable "client_name" {}
variable "domain" {}
variable "metadata_file" {}
variable "application_ready" {
  type = bool
}