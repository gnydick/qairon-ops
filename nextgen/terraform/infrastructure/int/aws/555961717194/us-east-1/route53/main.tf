module "public_dev_zone" {
  source = "../../../../../../templates/modules/aws/route53_zone"
  tier = "public"
  zone = "int.di.com."

  extra_tags = {
    Name: "int.di.com."
  }
}

module "private_dev_zone" {
  source = "../../../../../../templates/modules/aws/route53_private_zone"
  tier = "private"
  zone = "int.di.com."

  extra_tags = {
    Name: "int.di.com."
  }
    region = var.region
    vpc_id = data.terraform_remote_state.vpc.outputs.vpc_ids["vpc0"]
}
