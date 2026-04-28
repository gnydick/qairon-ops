variable "tfstate_region" {}
variable "wi_vpc_ids" {
  type = set(string)
}
variable "gmail_mx_records" {
  type = set(string)
}
variable "gen2_subdomains" {
  type = set(string)
}
variable "gen2_orgs_ns" {
  type = map(map(map(list(string))))
}

variable "public_zones" {
  type = set(string)
}

variable "mx_records" {
  type = map(set(string))
}
