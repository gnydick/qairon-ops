module "public_zones" {
  for_each = var.domains
  source = "../../../../../../templates/modules/aws/route53_zone"
  tier = "public"
  zone = each.value

  extra_tags = {
    Name:  "${each.value}."
  }
}

module "private_zones" {
  for_each = var.domains
  source = "../../../../../../templates/modules/aws/route53_private_zone"
  tier = "private"
  zone = each.value

  extra_tags = {
    Name:  "${each.value}."
  }
    region = var.region
    vpc_id = data.terraform_remote_state.vpc.outputs.vpc_ids["vpc0"]
}