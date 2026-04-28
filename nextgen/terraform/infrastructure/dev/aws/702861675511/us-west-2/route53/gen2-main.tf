module "gen2-public_dev_zone" {
  source = "../../../../../../templates/modules/aws/route53_zone"
  tier = "public"
  zone = "dev.gen2.ops.tl."

  extra_tags = {
    Name: "dev.gen2.ops.tl."
  }
}

module "gen2-private_dev_zone" {
  source = "../../../../../../templates/modules/aws/route53_private_zone"
  tier = "private"
  zone = "dev.gen2.ops.tl."

  extra_tags = {
    Name: "dev.gen2.ops.tl."
  }
    region = var.region
    vpc_id = data.terraform_remote_state.vpc.outputs.vpc_ids["vpc0"]
}
