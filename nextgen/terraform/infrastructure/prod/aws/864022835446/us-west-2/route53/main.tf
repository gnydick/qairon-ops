module "public_dev_zone" {
  source = "../../../../../../templates/modules/aws/route53_zone"
  tier = "public"
  zone = var.domain_name

  extra_tags = {
    Name: var.domain_name
  }
}

module "private_dev_zone" {
  source = "../../../../../../templates/modules/aws/route53_private_zone"
  tier = "private"
  zone = var.domain_name

  extra_tags = {
    Name: var.domain_name
  }
    region = var.region
    vpc_id = data.terraform_remote_state.vpc.outputs.vpc_ids["vpc0"]
}
