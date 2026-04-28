output "private_zone_id" {
  value = module.private.hosted_zone_id
}


output "public_zone_id" {
  value = module.public.hosted_zone_id
}

output "private_zone_arn" {
  value = module.private.hosted_zone_arn
}


output "public_zone_arn" {
  value = module.public.hosted_zone_arn
}
