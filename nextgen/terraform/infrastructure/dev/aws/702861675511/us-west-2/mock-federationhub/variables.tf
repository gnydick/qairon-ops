variable "tfstate_region" {}

variable "windows_tagged_secrets" {
  type = set(string)
}

variable "macos_tagged_secrets" {
  type = set(string)
}