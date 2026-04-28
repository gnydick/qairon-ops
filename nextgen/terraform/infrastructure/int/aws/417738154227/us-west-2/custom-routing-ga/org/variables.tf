variable "org_id" {}
variable "name" {}
variable cust_route_ga_config {
  type = object({
    ip_address_type          = string
    from_port                = number
    to_port                  = number
    endpoint_group_to_port   = number
    endpoint_group_from_port = number

  })
}
