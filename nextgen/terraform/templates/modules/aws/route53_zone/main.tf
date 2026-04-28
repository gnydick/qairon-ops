resource "aws_route53_zone" "zone" {
  name = var.zone
  tags = merge(var.extra_tags, { "Tier" : var.tier })
}

