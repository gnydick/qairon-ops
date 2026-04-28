module "public" {
  source = "../../../../../../../templates/modules/aws/route53_zone"
  tier   = "public"
  zone   = format("%s.gen2.ops.tl", var.zone)
}

module "public_ns" {
  for_each = var.ns_records
  source = "../../../../../../../templates/modules/aws/route53_zone_record"
  name   = format("%s.%s.gen2.ops.tl", each.key, var.zone)
  records = var.ns_records[each.key]["public"]
  ttl = "60"
  type = "NS"
  zone_id = module.public.hosted_zone_id
}

module "private" {
  source = "../../../../../../../templates/modules/aws/route53_private_zone"
  tier   = "private"
  zone   = format("%s.gen2.ops.tl", var.zone)
  region = var.region
  vpc_id = var.vpc_id
}

module "private_ns" {
  for_each = var.ns_records
  source = "../../../../../../../templates/modules/aws/route53_zone_record"
  name   = format("%s.%s.gen2.ops.tl", each.key, var.zone)
  records = var.ns_records[each.key]["private"]
  ttl = "60"
  type = "NS"
  zone_id = module.private.hosted_zone_id
}


