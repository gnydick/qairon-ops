module "public_dev_zone" {
  source = "../../../../../../templates/modules/aws/route53_zone"
  tier = "public"
  zone = "dev.di.imvu.gen2.ops.tl."

  extra_tags = {
    Name: "dev.di.imvu.gen2.ops.tl."
  }
}

module "private_dev_zone" {
  source = "../../../../../../templates/modules/aws/route53_private_zone"
  tier = "private"
  zone = "dev.di.imvu.gen2.ops.tl."

  extra_tags = {
    Name: "dev.di.imvu.gen2.ops.tl."
  }
    region = var.region
    vpc_id = data.terraform_remote_state.vpc.outputs.vpc_ids["vpc0"]
}
