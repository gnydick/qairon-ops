provider "aws" {
  region="us-west-2"
  default_tags {
    tags = local.global_tags
  }
}

module "route53_hosted_zone" {
  for_each = var.zones
  source = "../../../../../templates/modules/aws/route53_zone"
  zone = each.key
  tier = each.value["Tier"]
}


resource "aws_route53_record" "qairon-dot-com-cnames" {
  for_each = var.cname-records["qairon.com"]
  name = each.key
  type = "CNAME"
  records = [each.value]
  zone_id = module.route53_hosted_zone["qairon.com"].hosted_zone_id
  ttl = 1800
}






