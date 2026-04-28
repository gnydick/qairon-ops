resource "random_id" "obscure-ops-email-zone" {
  byte_length = 6

  lifecycle {
    prevent_destroy = true
  }
}
locals {
  base_domain             = lower(random_id.obscure-ops-email-zone.id)
  public_ops_email_domain = format("%s.qairon.com", local.base_domain)
}


# mx verification records for gmail
resource "aws_route53_record" "gmail-cname" {
  name    = "3xmoyzw4jzzu.fzde-fn1.qairon.com."
  type    = "CNAME"
  zone_id = module.public_ops_email_zone.hosted_zone_id
  records = ["gv-m5kovcxecj3seq.dv.googlehosted.com"]
  ttl     = 3600
}

#gmail mx records
resource "aws_route53_record" "gmail-mx" {
  name    = format("%s.qairon.com", local.base_domain)
  type    = "MX"
  zone_id = module.public_ops_email_zone.hosted_zone_id
  ttl     = 3600
  records = var.gmail_mx_records
}


module "public_ops_email_zone" {
  depends_on = [random_id.obscure-ops-email-zone]
  source     = "../../../../../../templates/modules/aws/route53_zone"
  tier       = "public"
  zone       = local.public_ops_email_domain

  extra_tags = {
    Name : local.public_ops_email_domain
  }
}


module "public_infra_zone" {
  source = "../../../../../../templates/modules/aws/route53_zone"
  tier   = "public"
  zone   = "infra.qairon.com."

  extra_tags = {
    Name : "infra.qairon.com."
  }
}

module "private_infra_zone" {
  source = "../../../../../../templates/modules/aws/route53_private_zone"
  tier   = "private"
  zone   = "infra.qairon.com."

  extra_tags = {
    Name : "infra.qairon.com."
  }
  region = var.region
  vpc_id = data.terraform_remote_state.vpc.outputs.vpc_ids["vpc0"]
}

resource "aws_route53_vpc_association_authorization" "qairon-com-vpcs" {
  for_each = var.wi_vpc_ids
  vpc_id   = each.key
  zone_id  = module.private_infra_zone.hosted_zone_id
}

module "public_zones" {
  for_each = var.public_zones
  source   = "../../../../../../templates/modules/aws/route53_zone"
  tier     = "public"
  zone     = each.key

  extra_tags = {
    Name : each.key
    Tier : "public"
  }
}

module "mx_records" {
  for_each = var.mx_records
  source = "./records"
  domain = each.key
  records = each.value
  ttl = 3600
  type = "MX"
  zone_id = module.public_zones[each.key].hosted_zone_id
}



module "gen2_orgs" {
  for_each = var.gen2_orgs_ns
  source = "./gen2_org"
  zone = each.key
  vpc_id = data.terraform_remote_state.vpc.outputs.vpc_ids["vpc0"]
  region   = var.region
  ns_records = each.value
}
