variable "tfstate_region" {}
variable "orgs" {
  type = set(string)
}
variable cust_route_ga_configs {
  type = map(object({
    ip_address_type          = string
    from_port                = number
    to_port                  = number
    endpoint_group_to_port   = number
    endpoint_group_from_port = number
  }))
}