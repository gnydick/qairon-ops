resource "aws_route53_record" "record" {
  name    = var.domain
  type    = var.type
  zone_id = var.zone_id
  records = var.records
  ttl     = var.ttl
}