output "private_hosted_zone_ids" {
  value = tomap({
  for k, zone in module.private_dns_zones : k => zone.hosted_zone_id
  })
}

output "public_hosted_zone_ids" {
  value = tomap({
  for k, zone in module.public_dns_zones : k => zone.hosted_zone_id
  })
}

output "private_hosted_zone_arn" {
  value = tomap({
  for k, zone in module.private_dns_zones : k => zone.hosted_zone_arn
  })
}

output "public_hosted_zone_arn" {
  value = tomap({
  for k, zone in module.public_dns_zones : k => zone.hosted_zone_arn
  })
}