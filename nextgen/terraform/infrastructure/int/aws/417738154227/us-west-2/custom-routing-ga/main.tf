module "custom_routing_gas" {
  source               = "./org"
  for_each             = var.orgs
  cust_route_ga_config = var.cust_route_ga_configs[each.key]
  org_id               = each.key
  name                 = format("%s-ga", each.key)
  public_zone_id       = data.terraform_remote_state.route53.outputs.public_hosted_zone_id[format("%s.qairon.com", each.key)]
  private_zone_id      = data.terraform_remote_state.route53.outputs.private_hosted_zone_id[format("%s.qairon.com", each.key)]
}