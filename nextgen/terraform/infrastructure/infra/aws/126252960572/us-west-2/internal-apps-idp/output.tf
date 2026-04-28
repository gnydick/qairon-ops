output "sso_client_ids" {
  value = tomap({
  for k, v in module.sso_clients : k => v.user_pool_client_id
  })
}
output "user_pool_client_ids" {
  value = tomap({
  for k, v in module.user_pool_clients : k => v.user_pool_client_id
  })
}

output "sso_client_secrets" {
  value = tomap({
  for k, v in module.sso_clients : k => v.client_secret
  })
  sensitive = true
}