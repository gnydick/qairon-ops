output "hosted_zone_id" {
  value = aws_route53_zone.zone.zone_id
}

output "hosted_zone_arn" {
  value = aws_route53_zone.zone.arn
}

output "name_servers" {
  value = aws_route53_zone.zone.name_servers
}