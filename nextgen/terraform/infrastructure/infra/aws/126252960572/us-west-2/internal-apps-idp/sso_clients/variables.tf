variable "application_ready" {
  type    = bool
  default = false
}
variable "user_pool_id" {}
variable "domain" {}
variable "saml_config" {
  type = object({
    sso_iam_provider = string,
    slo_redirect_url = string,
    sso_redirect_url = string,
    callback_url     = string,
  })
}
variable "metadata_file" {}
variable "client_name" {}

variable "client_flow" {
  type = object({
    explicit_auth_flows = set(string),
    generate_secret     = bool
  })
}