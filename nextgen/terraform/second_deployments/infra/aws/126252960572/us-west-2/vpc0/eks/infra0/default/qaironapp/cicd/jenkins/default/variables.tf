variable "azs" {
  type = list(string)
}
variable "tfstate_region" {}

variable "endpoint_service_principals" {
  type = list(string)
}