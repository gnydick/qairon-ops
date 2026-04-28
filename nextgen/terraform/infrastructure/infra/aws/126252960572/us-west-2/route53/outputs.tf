output "public_hosted_zone_ids" {
  value = tomap({
    for k, v in module.gen2_orgs : k => v.public_zone_id
  })
}

output "private_hosted_zone_ids" {
  value = tomap({
    for k, v in module.gen2_orgs : k => v.private_zone_id
  })
}

output "public_hosted_zone_arns" {
  value = tomap({
    for k, v in module.gen2_orgs : k => v.public_zone_arn
  })
}

output "private_hosted_zone_arn" {
  value = tomap({
    for k, v in module.gen2_orgs : k => v.private_zone_arn
  })
}




output "public_ops_email_zone_arn" {
  value = module.public_ops_email_zone.hosted_zone_arn
}

output "public_ops_email_zone_id" {
  value = module.public_ops_email_zone.hosted_zone_id
}

output "public_ops_email_full_domain" {
  value = local.public_ops_email_domain
}

output "public_ops_email_base_domain" {
  value = local.base_domain
}

output "public_zone_name_servers" {
  value = tomap({
  for k, v in module.public_zones : k => v.name_servers
  })
}

output "public_zone_arns" {
  value = tomap({
    for k, v in module.public_zones : k => v.hosted_zone_arn
  })
}


