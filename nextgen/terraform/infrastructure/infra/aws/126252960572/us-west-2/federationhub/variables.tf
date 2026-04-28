variable "tfstate_region" {}
variable "gamelift_account_ids" {
  type = set(string)
}
variable "windows_tagged_secrets" {
  type = set(string)
}

variable "macos_tagged_secrets" {
  type = set(string)
}

variable "macos_tagged_ssh_key_secrets" {
  type = set(string)
}
