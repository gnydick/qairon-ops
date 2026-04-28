resource "aws_route53_zone" "zone" {
  name = var.zone
  tags = merge(var.extra_tags, { "Tier" : var.tier })
  vpc {
    vpc_id = var.vpc_id
    vpc_region = var.region
  }

  lifecycle {
    ignore_changes = [vpc]
  }

}
