output "public_hosted_zone_id" {
  value = module.public_dev_zone.hosted_zone_id
}

output "public_hosted_zone_arn" {
  value = module.public_dev_zone.hosted_zone_arn
}


output "private_hosted_zone_arn" {
  value = module.private_dev_zone.hosted_zone_arn
}

output "private_hosted_zone_id" {
  value = module.private_dev_zone.hosted_zone_id
}

output "private_hosted_zone_name_servers"{
  value = module.private_dev_zone.name_servers
}

output "public_hosted_zone_name_servers" {
  value = module.public_dev_zone.name_servers
}
