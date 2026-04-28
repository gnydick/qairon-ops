module "public_dev_zone" {
  source = "../../../../../../templates/modules/aws/route53_zone"
  tier = "public"
  zone = "prod.qairon.com."

  extra_tags = {
    Name: "prod.qairon.com."
  }
}

module "private_dev_zone" {
  source = "../../../../../../templates/modules/aws/route53_private_zone"
  tier = "private"
  zone = "prod.qairon.com."

  extra_tags = {
    Name: "prod.qairon.com."
  }
    region = var.region
    vpc_id = data.terraform_remote_state.vpc.outputs.vpc_ids["vpc0"]
}
