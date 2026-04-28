variable "application_ready" {
  type    = bool
  default = false
}
variable "user_pool_id" {}
variable "domain" {}

variable "client_name" {}

variable "client_flow" {
  type = object({
    explicit_auth_flows = set(string),
    oauth_flows         = set(string),
    callback_url        = string,
    generate_secret     = bool
  })
}