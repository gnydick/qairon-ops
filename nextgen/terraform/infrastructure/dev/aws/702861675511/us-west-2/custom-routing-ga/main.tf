module "ga_logs_s3_bucket" {
  source = "../../../../../../templates/modules/aws/s3_uniq_v2"
  bucket_prefix = "custom-routing-ga"
  tags = local.global_tags
}


module "ga_configuration" {
  source = "../../../../../../templates/modules/aws/custom_routing_ga"
  flow_logs_enabled   = true
  flow_logs_s3_bucket = module.ga_logs_s3_bucket.bucket_name
  name             = var.name
  ip_address_type     = var.ip_address_type
  from_port = var.from_port
  to_port = var.to_port
  endpoint_group_from_port = var.endpoint_group_from_port
  endpoint_group_to_port = var.endpoint_group_to_port
}

resource "aws_route53_record" "public" {
  name    = var.name
  type    = "A"
  zone_id = data.terraform_remote_state.route53.outputs.public_hosted_zone_id
  alias {
    evaluate_target_health = false
    name                   = module.ga_configuration.global_accelerator_dns_name
    zone_id                = module.ga_configuration.global_accelerator_hosted_zone_id
  }
}

resource "aws_route53_record" "private" {
  name    = var.name
  type    = "A"
  zone_id = data.terraform_remote_state.route53.outputs.private_hosted_zone_id
  alias {
    evaluate_target_health = false
    name                   = module.ga_configuration.global_accelerator_dns_name
    zone_id                = module.ga_configuration.global_accelerator_hosted_zone_id
  }
}