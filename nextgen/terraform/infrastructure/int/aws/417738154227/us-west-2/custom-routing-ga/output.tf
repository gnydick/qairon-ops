output "org_bucket_names" {
  value = tomap({
    for k, v in module.custom_routing_gas : k => v.bucket_name
  })
}

output "org_bucket_ids" {
  value = tomap({
    for k, v in module.custom_routing_gas : k => v.bucket_id
  })
}

output "org_bucket_domain_names" {
  value = tomap({
    for k, v in module.custom_routing_gas : k => v.bucket_domain_name
  })
}

output "org_bucket_arns" {
  value = tomap({
    for k, v in module.custom_routing_gas : k => v.bucket_arn
  })
}

output "global_accelerator_ids" {
  value = tomap({
    for k, v in module.custom_routing_gas : k => v.global_accelerator_id
  })
}

output "endpoint_group_ids" {
  value = tomap({
    for k, v in module.custom_routing_gas : k => v.game_server_group_endpoint_group_id
  })
}
