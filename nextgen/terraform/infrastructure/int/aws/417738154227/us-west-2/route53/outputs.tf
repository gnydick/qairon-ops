output "public_hosted_zone_arn" {
  value = tomap({
  for k, zone in module.public_zones : k => zone.hosted_zone_arn
  })
}

output "private_hosted_zone_arn" {
  value = tomap({
  for k, zone in module.private_zones : k => zone.hosted_zone_arn
  })
}

output "public_hosted_zone_id" {
  value = tomap({
  for k, zone in module.public_zones : k => zone.hosted_zone_id
  })
}

output "private_hosted_zone_id" {
  value = tomap({
  for k, zone in module.private_zones : k => zone.hosted_zone_id
  })
}