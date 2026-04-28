variable "zones" {
  type = map(map(string))
}

variable "tier" {}
variable "subdomains" {
  type = map(map(map(string)))
}
variable "qairon-com-delegated_subdomains" {
  type = map(set(string))
}
variable "cname-records" {
  type = map(map(string))
}



