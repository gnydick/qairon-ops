variable "tfstate_region" {}
variable "user_pool_name" {}
variable "ident_pool_name" {}

variable "application_ready" {
  type    = bool
  default = false
}
variable "sso_clients" {
  type = set(string)
}

variable "user_pool_clients" {
  type = set(string)
}

variable "domain" {}

variable "saml_config" {
  type = map(object({
    sso_iam_provider = string,
    slo_redirect_url = string,
    sso_redirect_url = string,
    callback_url     = string,
  }))
}

variable "client_flows" {
  type = map(object({
    explicit_auth_flows = set(string),
    oauth_flows         = set(string),
    callback_url        = string,
    generate_secret     = bool
  }))
}