module "sso_clients" {
  depends_on        = [var.application_ready]
  for_each          = var.sso_clients
  source            = "./sso_clients"
  domain            = var.domain
  user_pool_id      = data.terraform_remote_state.cognito.outputs.user_pool_id
  application_ready = var.application_ready
  saml_config     = var.saml_config[each.key]
  metadata_file     = file("${path.module}/metadata/${each.key}.xml")
  client_name       = each.key
  client_flow       = var.client_flows[each.key]
}


module "user_pool_clients" {
  depends_on        = [var.application_ready]
  for_each          = var.user_pool_clients
  source            = "./user_pool_clients"
  domain            = var.domain
  user_pool_id      = data.terraform_remote_state.cognito.outputs.user_pool_id
  application_ready = var.application_ready
  client_name       = each.key
  client_flow       = var.client_flows[each.key]
}