module "public_dns_zones" {
  for_each = var.public_domain_names
  source = "../../../../../../templates/modules/aws/route53_zone"
  tier = "public"
  zone = each.key

  extra_tags = {
    Name: each.key
  }
}

module "private_dns_zones" {
  for_each = var.private_domain_names
  source = "../../../../../../templates/modules/aws/route53_private_zone"
  tier = "private"
  zone = each.key

  extra_tags = {
    Name: each.key
  }
  region = var.region
  vpc_id = data.terraform_remote_state.vpc.outputs.vpc_ids["vpc0"]
}
